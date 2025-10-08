# Windows VM Outputs
output "windows_vm_id" {
  description = "The ID of the Windows virtual machine"
  value       = module.windows_vm.resource_id
}

output "windows_vm_name" {
  description = "The name of the Windows virtual machine"
  value       = module.windows_vm.name
}

output "windows_vm_public_ip" {
  description = "The public IP address of the Windows VM"
  value       = var.windows_vm_public_ip_id != "" ? module.windows_vm.network_interfaces.nic1.private_ip_address : null
}

# Linux VM Outputs
output "linux_vm_id" {
  description = "The ID of the Linux virtual machine"
  value       = module.linux_vm.resource_id
}

output "linux_vm_name" {
  description = "The name of the Linux virtual machine"
  value       = module.linux_vm.name
}

output "linux_vm_public_ip" {
  description = "The public IP address of the Linux VM"
  value       = var.linux_vm_public_ip_id != "" ? module.linux_vm.virtual_machine_azurerm.public_ip_address : null
}

# Key Vault Secret Output
output "vm_admin_password_secret_name" {
  description = "The name of the Key Vault secret containing the VM admin password"
  value       = azurerm_key_vault_secret.vm_admin_password.name
}

output "windows_admin_username" {
  description = "The admin username of the Windows virtual machine"
  value       = var.vm_admin_username
  sensitive   = true
}

output "windows_admin_password" {
  description = "The admin password of the Windows virtual machine"
  value       = random_password.vm_admin_password.result
  sensitive   = true
}

output "linux_admin_username" {
  description = "The admin username of the Linux virtual machine"
  value       = var.linux_vm_admin_username
  sensitive   = true
}

output "ssh_public_key" {
  description = "The SSH public key used for the Linux VM"
  value       = var.linux_vm_ssh_public_key
  sensitive   = true
}

# Subnet Outputs
output "windows_vm_subnet_id" {
  description = "The ID of the Windows VM subnet"
  value       = var.windows_vm_subnet_id
}

output "linux_vm_subnet_id" {
  description = "The ID of the Linux VM subnet"
  value       = var.linux_vm_subnet_id
}