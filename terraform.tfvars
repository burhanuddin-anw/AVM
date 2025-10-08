location            = "UK South"
resource_group_name = "rg-avm"

# Windows VM Configuration
vm_admin_username   = "azureuser"
vm_size             = "Standard_B2ms"
windows_10_sku      = "win10-22h2-pro-g2"
vm_disk_size_gb     = 128

# Linux VM Configuration
linux_vm_admin_username = "azureuser"
linux_vm_ssh_public_key = "C:/Users/burhanuddin/.ssh/id_rsa.pub"
linux_vm_size           = "Standard_B2s"
linux_vm_disk_size_gb   = 30

# Network Configuration
# Network Configuration
vnet_address_space = ["10.0.0.0/16"]
subnet_address_prefixes = {
  default      = ["10.0.1.0/24"]
  windows_vm   = ["10.0.2.0/24"]  # For Windows VMs
  linux_vm     = ["10.0.3.0/24"]  # For Linux VMs
  aks          = ["10.0.4.0/24"]
  
#   vm           = ["10.0.2.0/24"]  # Added required "vm" subnet
#   vm_sub       = ["10.0.3.0/24"]  # Keep this if needed by other resources
}
# AKS Configuration
aks_kubernetes_version = "1.31.10"
aks_node_count        = 2
aks_vm_size           = "Standard_D2s_v3"

# Security
allowed_rdp_source_addresses = ["0.0.0.0/0"]
key_vault_soft_delete_retention_days = 7