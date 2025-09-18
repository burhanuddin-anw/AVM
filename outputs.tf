output "vm_subnet_resource_id" {
  value = data.azurerm_subnet.vm_subnet.id
}

output "key_vault_uri" {
  value = module.key_vault.uri
}

output "vm_public_ip" {
  value = azurerm_public_ip.vm_public_ip.ip_address
}

output "aks_cluster_name" {
  value = module.aks.name
}

output "vm_admin_username" {
  value = module.virtual_machine.admin_username
}

output "key_vault_secret_name" {
  value = azurerm_key_vault_secret.vm_admin_password.name
  description = "Name of the Key Vault secret containing the VM admin password"
}

output "vm_name" {
  value = module.virtual_machine.name
}

output "rdp_connection_info" {
  value = "RDP Connection: ${azurerm_public_ip.vm_public_ip.ip_address}:3389"
}
# output "function_app_url" {
#   value = module.function_app.default_hostname
# }

# output "aks_kube_config" {
#   value     = module.aks.kube_config_raw
#   sensitive = true
# }