terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.7"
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

# Network Module
module "network" {
  source = "./modules/network"
  
  location            = var.location
  resource_group_name = var.resource_group_name
  suffix              = random_string.suffix.result
  vnet_address_space  = var.vnet_address_space
  subnet_address_prefixes = var.subnet_address_prefixes
}

# Key Vault Module
module "keyvault" {
  source = "./modules/keyvault"
  
  location            = var.location
  resource_group_name = var.resource_group_name
  suffix              = random_string.suffix.result
  tenant_id           = data.azurerm_client_config.current.tenant_id
  current_user_object_id = data.azurerm_client_config.current.object_id
  
  depends_on = [
    azurerm_resource_group.main
  ]
}

# Virtual Machine Module
module "vm" {
  source = "./modules/vm"
  
  location            = var.location
  resource_group_name = var.resource_group_name
  suffix              = random_string.suffix.result
  vm_admin_username   = var.vm_admin_username
  vm_size             = var.vm_size
  windows_10_sku      = var.windows_10_sku
  vm_disk_size_gb     = var.vm_disk_size_gb
  key_vault_id        = module.keyvault.key_vault_id
  vm_subnet_id        = module.network.subnet_ids.vm
  public_ip_id        = module.network.public_ip_id
  
  depends_on = [
    module.network,
    module.keyvault
  ]
}

# AKS Module
module "aks" {
  source = "./modules/aks"
  
  location            = var.location
  resource_group_name = var.resource_group_name
  suffix              = random_string.suffix.result
  aks_subnet_id       = module.network.subnet_ids.aks
  
  depends_on = [
    module.network
  ]
}

# Function App Module
module "functionapp" {
  source = "./modules/functionapp"
  
  location            = var.location
  resource_group_name = var.resource_group_name
  suffix              = random_string.suffix.result
  function_subnet_id  = module.network.subnet_ids.default
  
  depends_on = [
    module.network
  ]
}

# Imported VM (kept as is since it's an imported resource)
# resource "azurerm_linux_virtual_machine" "imported_vm" {
#   name                = "importvm-test"
#   location            = "uksouth"
#   resource_group_name = "rg-avm"
#   size                = "Standard_DS1_v2"
#   admin_username      = "azureuser"
#   zone                = "1"
  
#   network_interface_ids = [
#     "/subscriptions/e3af240d-e93d-4a98-ad45-a9b590d71ed6/resourceGroups/rg-avm/providers/Microsoft.Network/networkInterfaces/importvm-test94_z1"
#   ]
  
#   disable_password_authentication = true
#   secure_boot_enabled            = true
#   vtpm_enabled                   = true
  
#   admin_ssh_key {
#     username   = "azureuser"
#     public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCvquYURfIvaNYUhfr3JcMz+EFNAt7gxxBYtVpDse08YuPL89vQET24ARdy45TIofvpOKO0wvBCbSzKznACYz9Am3h8I3TT95JBKiKxyH6RAh9nL4t/EEpQ8Jzqkos2JbQ0SL8yygQCLS7FN0Jxg/21lRuZxSb3YVtfl2DOu8e5FRTWEsZt962F88J1mXN061BCrwRw3S3BIsFH3Q9ctwICZevEJN7d+ENTmXUfYQTOZP+0mDMJgY5nVkXWrGFfvGhW19K6IJSqaS78ILUnORpR+l/pYlSvn857jIH2X1eYuZKV/bpba7WqiULRpWsGya7PkmzTacS2wq6YOBowvdQLvPLQn9omeQ/tgxB0tIIHZsTLqSLzEhxsMiGuyXf7fEa8cd71Xh6pLbDarWnIgmlTljyUoSzFTxWK8I6e83y3Z17ShyQzR+UAXNul6hY5Od/H9wwBzDpcSV+61QR+Xnsl17qQgKmN/gPFjJxLvQ6b5SUuDm9LLzovr5HMYxv3dP0= generated-by-azure"
#   }

#   os_disk {
#     caching              = "ReadWrite"
#     storage_account_type = "Premium_LRS"
#     disk_size_gb         = 30
#   }

#   source_image_reference {
#     publisher = "canonical"
#     offer     = "ubuntu-24_04-lts"
#     sku       = "server"
#     version   = "latest"
#   }

#   lifecycle {
#     ignore_changes = [
#       admin_ssh_key,
#       user_data,
#       tags
#     ]
#   }
# }