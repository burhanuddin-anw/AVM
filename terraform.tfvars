location            = "UK South"
resource_group_name = "rg-avm"

# VM Configuration
vm_admin_username   = "azureuser"
vm_size             = "Standard_B2ms"
windows_10_sku      = "win10-22h2-pro-g2"
vm_disk_size_gb     = 128

# Network Configuration
vnet_address_space = ["10.0.0.0/16"]
subnet_address_prefixes = {
  default = ["10.0.1.0/24"]
  vm      = ["10.0.2.0/24"]
  aks     = ["10.0.3.0/24"]
  vm-sub  = ["10.0.4.0/24"]
}

# AKS Configuration
aks_kubernetes_version = "1.31.10"
aks_node_count        = 2
aks_vm_size           = "Standard_D2s_v3"

# Security
allowed_rdp_source_addresses = ["0.0.0.0/0"]
key_vault_soft_delete_retention_days = 7
