# Create the Key Vault
resource "azurerm_key_vault" "this" {
  name                = "kv-${var.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  
  tenant_id = var.tenant_id
  
  sku_name = "standard"
  
  enabled_for_disk_encryption     = true
  enabled_for_deployment          = true
  enabled_for_template_deployment = true
  
  # Enable soft delete but don't require purge permissions
  purge_protection_enabled   = false
  soft_delete_retention_days = var.key_vault_soft_delete_retention_days
  
  network_acls {
    default_action = "Allow"
    bypass         = "AzureServices"
  }
  
  tags = var.tags
  
  lifecycle {
    ignore_changes = [
      # Ignore changes to access policies as they're managed separately
      access_policy,
      network_acls
    ]
  }
}