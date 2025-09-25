output "function_app_id" {
  description = "The ID of the Function App"
  value       = module.function_app.resource.id
}

output "function_app_name" {
  description = "The name of the Function App"
  value       = module.function_app.name
}

output "storage_account_name" {
  description = "The name of the storage account used by the Function App"
  value       = module.storage_account.name
}

output "storage_account_connection_string" {
  description = "The connection string for the storage account"
  value       = module.storage_account.resource.primary_connection_string
  sensitive   = true
}
