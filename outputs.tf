# Network Outputs
output "vnet_id" {
  description = "The ID of the virtual network"
  value       = module.network.vnet_id
}

output "subnet_ids" {
  description = "Map of subnet names to their IDs"
  value       = module.network.subnet_ids
}

# Debug outputs for subnet IDs
output "debug_windows_vm_subnet_id" {
  description = "Windows VM Subnet ID"
  value       = module.network.subnet_ids["windows_vm"]
}

output "debug_linux_vm_subnet_id" {
  description = "Linux VM Subnet ID"
  value       = module.network.subnet_ids["linux_vm"]
}

output "debug_all_subnet_ids" {
  description = "All subnet IDs from the network module"
  value       = module.network.subnet_ids
}

# Key Vault Outputs
output "key_vault_id" {
  description = "The ID of the Key Vault"
  value       = module.keyvault.key_vault_id
}

output "key_vault_name" {
  description = "The name of the Key Vault"
  value       = module.keyvault.key_vault_name
}

# Windows VM Outputs
output "windows_vm_id" {
  description = "The ID of the Windows virtual machine"
  value       = module.vm.windows_vm_id
  sensitive   = true
}

output "windows_vm_name" {
  description = "The name of the Windows virtual machine"
  value       = module.vm.windows_vm_name
}

output "windows_vm_public_ip" {
  description = "The public IP address of the Windows VM"
  value       = module.vm.windows_vm_public_ip
}

output "rdp_connection_info" {
  description = "RDP connection information for the Windows VM"
  value       = "RDP Connection: ${module.vm.windows_vm_public_ip}:3389"
  sensitive   = true
}

output "windows_admin_username" {
  description = "The admin username for the Windows VM"
  value       = module.vm.windows_admin_username
  sensitive   = true
}

# Linux VM Outputs
output "linux_vm_id" {
  description = "The ID of the Linux virtual machine"
  value       = module.vm.linux_vm_id
  sensitive   = true
}

output "linux_vm_name" {
  description = "The name of the Linux virtual machine"
  value       = module.vm.linux_vm_name
}

output "linux_vm_public_ip" {
  description = "The public IP address of the Linux VM"
  value       = module.vm.linux_vm_public_ip
}

output "ssh_connection_info" {
  description = "SSH connection information for the Linux VM"
  value       = "SSH Connection: ${module.vm.linux_admin_username}@${module.vm.linux_vm_public_ip}"
  sensitive   = true
}

output "linux_admin_username" {
  description = "The admin username for the Linux VM"
  value       = module.vm.linux_admin_username
  sensitive   = true
}

# AKS Outputs
output "aks_cluster_name" {
  value       = module.aks.aks_name
}

output "aks_kube_config" {
  description = "The kubeconfig for the AKS cluster"
  value       = module.aks.kube_config
  sensitive   = true
}

# Function App Outputs
output "function_app_name" {
  description = "The name of the Function App"
  value       = module.functionapp.function_app_name
}

output "function_app_url" {
  description = "The default hostname of the Function App"
  value       = "https://${module.functionapp.function_app_name}.azurewebsites.net"
}

output "storage_account_name" {
  description = "The name of the storage account used by the Function App"
  value       = module.functionapp.storage_account_name
}
# Network Outputs
output "windows_vm_subnet_id" {
  description = "The ID of the Windows VM subnet"
  value       = module.network.windows_vm_subnet_id
}

output "linux_vm_subnet_id" {
  description = "The ID of the Linux VM subnet"
  value       = module.network.linux_vm_subnet_id
}

output "windows_nsg_id" {
  description = "The ID of the Network Security Group for Windows VM"
  value       = module.network.windows_nsg_id
}

output "linux_nsg_id" {
  description = "The ID of the Network Security Group for Linux VM"
  value       = module.network.linux_nsg_id
}
# output "windows_vm_subnet_id" {
#   value = module.network.windows_vm_subnet_id
# }

# output "linux_vm_subnet_id" {
#   value = module.network.linux_vm_subnet_id
# }