terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azapi = {
      source  = "azure/azapi"
      version = "~> 2.5.0"
    }
    modtm = {
      source  = "azure/modtm"
      version = "~> 0.3"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.9"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = true
    }
  }
  subscription_id = "e3af240d-e93d-4a98-ad45-a9b590d71ed6"
  use_cli = true
  use_oidc = true
}

provider "azapi" {
  subscription_id = "e3af240d-e93d-4a98-ad45-a9b590d71ed6"
  use_cli = true
  use_oidc = true
}

provider "modtm" {}

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location
}

# Random string for unique naming
resource "random_string" "suffix" {
  length  = 8
  special = false
  upper   = false
  keepers = {
    # Change this value to force new random string
    timestamp = "2024-v2"
  }
}

data "azurerm_client_config" "current" {}

# Key Vault using AVM
module "key_vault" {
  source  = "Azure/avm-res-keyvault-vault/azurerm"
  version = "~> 0.5"

  name                = "kv-${random_string.suffix.result}"
  location            = var.location
  resource_group_name = var.resource_group_name
  
  tenant_id = data.azurerm_client_config.current.tenant_id
  
  sku_name = "standard"
  
  enabled_for_disk_encryption     = true
  enabled_for_deployment          = true
  enabled_for_template_deployment = true
  
  purge_protection_enabled   = false
  soft_delete_retention_days = 7
  
  network_acls = {
    default_action = "Allow"
    bypass         = "AzureServices"
  }

  # Enable legacy access policies
  legacy_access_policies_enabled = true
  
  legacy_access_policies = {
    "current_user" = {
      object_id = data.azurerm_client_config.current.object_id
      
      key_permissions = [
        "Get", "List", "Create", "Delete", "Update"
      ]
      
      secret_permissions = [
        "Get", "List", "Set", "Delete"
      ]
    }
  }
  depends_on = [ 
    azurerm_resource_group.main
  ]
}

# Unified Virtual Network for VM and AKS
module "virtual_network" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "~> 0.2"

  location            = var.location
  resource_group_name = var.resource_group_name
  name                = "vnet-${random_string.suffix.result}"
  address_space       = var.vnet_address_space

  subnets = {
    default = {
      name             = "default"
      address_prefixes = var.subnet_address_prefixes.default
      service_endpoints = ["Microsoft.Storage"]
      delegations = [
        {
          name = "Microsoft.Web.serverFarms"
          service_delegation = {
            name    = "Microsoft.Web/serverFarms"
            actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
          }
        }
      ]
    }
    vm = {
      name             = "vm-subnet"
      address_prefixes = var.subnet_address_prefixes.vm
    }
    aks = {
      name             = "aks-subnet"
      address_prefixes = var.subnet_address_prefixes.aks
    }
  }

  tags = var.tags

  depends_on = [
    azurerm_resource_group.main
  ]
}

# Public IP for VM
resource "azurerm_public_ip" "vm_public_ip" {
  name                = "pip-vm-${random_string.suffix.result}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  depends_on = [
    azurerm_resource_group.main
  ]
}

# Network Security Group for Windows VM
resource "azurerm_network_security_group" "vm_nsg" {
  name                = "nsg-vm-${random_string.suffix.result}"
  location            = var.location
  resource_group_name = var.resource_group_name

  security_rule {
    name                        = "AllowRDP"
    priority                    = 1001
    direction                   = "Inbound"
    access                      = "Allow"
    protocol                    = "Tcp"
    source_port_range           = "*"
    destination_port_range      = "3389"
    source_address_prefixes     = ["0.0.0.0/0"]  # Use a list instead of single prefix
    destination_address_prefix  = "*"
  }

  security_rule {
    name                        = "AllowWinRM"
    priority                    = 1002
    direction                   = "Inbound"
    access                      = "Allow"
    protocol                    = "Tcp"
    source_port_range           = "*"
    destination_port_range      = "5985-5986"
    source_address_prefixes     = ["0.0.0.0/0"]  # Use a list instead of single prefix
    destination_address_prefix  = "*"
  }
  
  # security_rule {
  #   name                        = "AllowHTTPS"
  #   priority                    = 1012
  #   direction                   = "Inbound"
  #   access                      = "Allow"
  #   protocol                    = "Tcp"
  #   source_port_range           = "*"
  #   destination_port_range      = "443"
  #   source_address_prefixes     = ["0.0.0.0/0"]
  #   destination_address_prefix  = "*"
  # }

  depends_on = [
    azurerm_resource_group.main
  ]
}
# Generate a random password for the Windows VM
resource "random_password" "vm_admin_password" {
  length  = 16
  special = true
  upper   = true
  lower   = true
  numeric = true
}

# Store the VM password in Key Vault
resource "azurerm_key_vault_secret" "vm_admin_password" {
  name         = "vm-admin-password"
  value        = random_password.vm_admin_password.result
  key_vault_id = module.key_vault.resource_id

  depends_on = [
    module.key_vault,
    random_password.vm_admin_password
  ]
}

# Data source to get the VM subnet after VNet is created
data "azurerm_subnet" "vm_subnet" {
  name                 = "vm-subnet"
  virtual_network_name = module.virtual_network.name
  resource_group_name  = var.resource_group_name

  depends_on = [
    module.virtual_network
  ]
}

# Windows Virtual Machine using AVM
module "virtual_machine" {
  source  = "Azure/avm-res-compute-virtualmachine/azurerm"
  version = "~> 0.15"

  location            = var.location
  resource_group_name = var.resource_group_name
  name                = "vm-${random_string.suffix.result}"
  zone                = "1"

  admin_username = var.vm_admin_username
  admin_password = random_password.vm_admin_password.result
  sku_size       = var.vm_size
  
  # Windows 10 Desktop image - Updated to use correct SKU
  source_image_reference = {
    publisher = "MicrosoftWindowsDesktop"
    offer     = "Windows-10"
    sku       = var.windows_10_sku
    version   = "latest"
  }
  
  os_disk = {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
    disk_size_gb         = var.vm_disk_size_gb
  }

  # Disable encryption at host to avoid the feature requirement
  encryption_at_host_enabled = false

  network_interfaces = {
    primary = {
      name = "nic-${random_string.suffix.result}"
      ip_configurations = {
        primary = {
          name                          = "ipconfig1"
          primary                       = true
          private_ip_address_allocation = "Dynamic"
          private_ip_subnet_resource_id = module.virtual_network.subnets["vm"].resource_id
          public_ip_address_resource_id = azurerm_public_ip.vm_public_ip.id
        }
      }
    }
  }

  # Enable WinRM for remote management
  provision_vm_agent = true
  
  depends_on = [
    data.azurerm_subnet.vm_subnet,
    azurerm_public_ip.vm_public_ip,
    random_password.vm_admin_password
  ]
}

# Associate NSG with VM subnet
resource "azurerm_subnet_network_security_group_association" "vm_nsg_association" {
  subnet_id                 = data.azurerm_subnet.vm_subnet.id
  network_security_group_id = azurerm_network_security_group.vm_nsg.id

  depends_on = [
    data.azurerm_subnet.vm_subnet,
    azurerm_network_security_group.vm_nsg
  ]
}

# App Service Plan (Consumption) for Function App
module "service_plan" {
  source  = "Azure/avm-res-web-serverfarm/azurerm"
  version = "~> 0.3"

  name                = "asp-${random_string.suffix.result}"
  resource_group_name = var.resource_group_name
  location            = var.location

  sku_name = "B1"  # Basic B1 plan which supports worker_count
  os_type  = "Windows"
  worker_count = 1  # Set to minimum required worker count
  zone_balancing_enabled = false  # Disable zone balancing for B1 SKU

  depends_on = [
    azurerm_resource_group.main
  ]
}

module "storage_account" {
  source  = "Azure/avm-res-storage-storageaccount/azurerm"
  version = "~> 0.3"

  name                = "st${random_string.suffix.result}"
  resource_group_name = var.resource_group_name
  location            = var.location

  account_tier                      = "Standard"
  account_replication_type          = "LRS"
  account_kind                      = "StorageV2"
  shared_access_key_enabled         = true
  default_to_oauth_authentication   = false
  # Storage account configuration for Function App
  public_network_access_enabled     = true
  min_tls_version                   = "TLS1_2"
  allow_nested_items_to_be_public   = false
  cross_tenant_replication_enabled  = false

  # Network rules to allow necessary access
  network_rules = {
    default_action = "Allow"  # Changed from Deny to Allow to avoid 403 errors
    bypass         = ["AzureServices", "Metrics", "Logging"]
    ip_rules       = []
    virtual_network_subnet_ids = [
      module.virtual_network.subnets["default"].resource_id
    ]
  }

  # Enable blob services and set up CORS
  blob_properties = {
    cors_rule = [
      {
        allowed_headers    = ["*"]
        allowed_methods    = ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
        allowed_origins    = ["*"]
        exposed_headers    = ["*"]
        max_age_in_seconds = 3600
      }
    ]
  }

  depends_on = [
    azurerm_resource_group.main
  ]
}

# Function App with proper storage account integration
module "function_app" {
  source  = "Azure/avm-res-web-site/azurerm"
  version = "~> 0.3"

  name                = "func-${random_string.suffix.result}"
  resource_group_name = var.resource_group_name
  location            = var.location

  kind     = "functionapp"
  os_type  = "Windows"
  https_only = true

  service_plan_resource_id = module.service_plan.resource.id
  storage_account_name     = module.storage_account.name
  storage_account_access_key = module.storage_account.resource.primary_access_key

  # Add VNet integration
  virtual_network_subnet_id = module.virtual_network.subnets["default"].resource_id

  app_settings = {
    FUNCTIONS_WORKER_RUNTIME       = "dotnet"
    WEBSITE_RUN_FROM_PACKAGE      = "1"
    AzureWebJobsStorage           = module.storage_account.resource.primary_connection_string
    WEBSITE_CONTENTAZUREFILECONNECTIONSTRING = module.storage_account.resource.primary_connection_string
    WEBSITE_CONTENTSHARE          = "function-content"
    WEBSITE_VNET_ROUTE_ALL        = "1"  # Route all traffic through VNet
  }

  site_config = {
    application_stack = {
      "default" = {
        dotnet_version = "v6.0"
      }
    }
    vnet_route_all_enabled = true  # Enable VNet routing
  }

  depends_on = [
    module.storage_account,
    module.service_plan
  ]
}

# AKS Cluster using AVM
module "aks" {
  source  = "Azure/avm-res-containerservice-managedcluster/azurerm"
  version = "~> 0.2"

  name                = "aks-${random_string.suffix.result}"
  location            = var.location
  resource_group_name = var.resource_group_name

  dns_prefix         = "aks-${random_string.suffix.result}"
  kubernetes_version = "1.31.10"
  sku_tier          = "Premium"

  managed_identities = {
    system_assigned = true
  }

  # Azure AD integration and local account disabling removed to allow cluster creation without AAD

  default_node_pool = {
    name           = "default"
    vm_size        = "Standard_D2s_v3"
    node_count     = 2
    vnet_subnet_id = module.virtual_network.subnets["aks"].resource_id
  }

  network_profile = {
    network_plugin      = "azure"
    network_policy      = "azure"
    service_cidr        = "172.16.0.0/16"    # Changed to avoid conflict
    dns_service_ip      = "172.16.0.10"      # Must be within service_cidr range
    # Removed pod_cidr as it's not compatible with Azure CNI without overlay mode
  }
  # Explicitly enable local accounts since AAD is not used
  local_account_disabled = false
  
  depends_on = [ 
    module.virtual_network
  ]
}
