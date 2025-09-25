output "key_vault_id" {
  description = "The ID of the Key Vault"
  value       = module.key_vault.resource_id
}

output "key_vault_name" {
  description = "The name of the Key Vault"
  value       = module.key_vault.name
}
