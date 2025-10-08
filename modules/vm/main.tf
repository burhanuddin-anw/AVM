# Generate a random password for the Windows VM
resource "random_password" "vm_admin_password" {
  length  = 16
  special = true
  upper   = true
  lower   = true
  numeric = true
  
  # Ensure a new password is generated if the Key Vault changes
  keepers = {
    key_vault_id = var.key_vault_id
  }
}

# Store the VM password in Key Vault
resource "azurerm_key_vault_secret" "vm_admin_password" {
  name            = "vm-admin-password-${substr(md5(var.key_vault_id), 0, 8)}"  # Unique name based on Key Vault ID
  value           = random_password.vm_admin_password.result
  key_vault_id    = var.key_vault_id
  content_type    = "password"
  expiration_date = timeadd(timestamp(), "87600h")  # 10 years from now
  lifecycle {
    prevent_destroy = false
  }
}

# Windows VM using Azure Verified Module
module "windows_vm" {
  source  = "Azure/avm-res-compute-virtualmachine/azurerm"
  version = "~> 0.19.3"

  name                = "win-${substr(var.suffix, 0, 8)}"
  resource_group_name = var.resource_group_name
  location            = var.location
  zone                = "1"
  
  # VM Configuration
  sku_size       = var.vm_size
  admin_username = var.vm_admin_username
  admin_password = random_password.vm_admin_password.result
  
  # Network Interfaces
  network_interfaces = {
    nic1 = {
      name = "nic-win-${var.suffix}"
      ip_configurations = {
        ipconfig1 = {
          name                          = "ipconfig1"
          private_ip_subnet_resource_id = var.windows_vm_subnet_id
          private_ip_address_allocation = "Dynamic"
          public_ip_address_resource_id = var.windows_vm_public_ip_id
        }
      }
    }
  }

  # OS Disk
  os_disk = {
    name                 = "osdisk-win-${var.suffix}"
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
    disk_size_gb         = var.vm_disk_size_gb
  }

  # Source Image
  source_image_reference = {
    publisher = "MicrosoftWindowsDesktop"
    offer     = "Windows-10"
    sku       = var.windows_10_sku
    version   = "latest"
  }

  # System Assigned Identity
  managed_identities = {
    system_assigned = true
  }

  # Enable telemetry
  enable_telemetry = true

  # Tags
  tags = var.tags
}

# Linux VM using Azure Verified Module
module "linux_vm" {
  source  = "Azure/avm-res-compute-virtualmachine/azurerm"
  version = "~> 0.19.3"

  name                = "lnx-${substr(var.suffix, 0, 8)}"
  resource_group_name = var.resource_group_name
  location            = var.location
  zone                = "1"
  os_type             = "linux"
  
  # VM Configuration
  sku_size       = var.linux_vm_size
  admin_username = var.linux_vm_admin_username
  
  # Network Interfaces
  network_interfaces = {
    nic1 = {
      name = "nic-lnx-${var.suffix}"
      ip_configurations = {
        ipconfig1 = {
          name                          = "ipconfig1"
          private_ip_subnet_resource_id = var.linux_vm_subnet_id
          private_ip_address_allocation = "Dynamic"
          public_ip_address_resource_id = var.linux_vm_public_ip_id
        }
      }
    }
  }

  # OS Disk Configuration
  os_disk = {
    name                 = "osdisk-lnx-${var.suffix}-${formatdate("YYYYMMDDhhmm", timestamp())}"
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = var.linux_vm_disk_size_gb
  }

  # Source Image (Ubuntu 22.04 LTS)
  source_image_reference = {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  # SSH Configuration
  admin_ssh_keys = [
    {
      username   = var.linux_vm_admin_username
      public_key = file(var.linux_vm_ssh_public_key)
    }
  ]

  # System Assigned Identity
  managed_identities = {
    system_assigned = true
  }
}
  # Tags
