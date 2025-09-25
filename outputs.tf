# Network Outputs
output "vnet_id" {
  description = "The ID of the virtual network"
  value       = module.network.vnet_id
}

output "subnet_ids" {
  description = "Map of subnet names to their IDs"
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

# VM Outputs
output "vm_id" {
  description = "The ID of the virtual machine"
  value       = module.vm.vm_id
  sensitive   = true
}

output "vm_name" {
  description = "The name of the virtual machine"
  value       = module.vm.vm_name
}

output "vm_public_ip" {
  description = "The public IP address of the virtual machine"
  value       = module.network.public_ip_address
}

output "rdp_connection_info" {
  description = "RDP connection information for the Windows VM"
  value       = "RDP Connection: ${module.network.public_ip_address}:3389"
  sensitive   = true
}

# AKS Outputs
output "aks_cluster_name" {
  description = "The name of the AKS cluster"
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