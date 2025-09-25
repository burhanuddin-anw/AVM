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
  key_vault_id = var.key_vault_id
}

# Windows Virtual Machine using AVM
module "virtual_machine" {
  source  = "Azure/avm-res-compute-virtualmachine/azurerm"
  version = "~> 0.19.3"

  location            = var.location
  resource_group_name = var.resource_group_name
  name                = "vm-${var.suffix}"
  zone                = "1"

  admin_username = var.vm_admin_username
  admin_password = random_password.vm_admin_password.result
  sku_size       = var.vm_size
  
  # Windows 10 Desktop image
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
      name = "nic-${var.suffix}"
      ip_configurations = {
        primary = {
          name                          = "ipconfig1"
          primary                       = true
          private_ip_address_allocation = "Dynamic"
          private_ip_subnet_resource_id = var.vm_subnet_id
          public_ip_address_resource_id = var.public_ip_id
        }
      }
    }
  }

  # Enable WinRM for remote management
  provision_vm_agent = true
}
