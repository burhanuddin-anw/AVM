output "vm_id" {
  description = "The ID of the virtual machine"
  value       = module.virtual_machine.resource.id
}

output "vm_name" {
  description = "The name of the virtual machine"
  value       = module.virtual_machine.name
}

output "admin_username" {
  description = "The admin username of the virtual machine"
  value       = var.vm_admin_username
  sensitive   = true
}

output "admin_password" {
  description = "The admin password of the virtual machine"
  value       = random_password.vm_admin_password.result
  sensitive   = true
}
