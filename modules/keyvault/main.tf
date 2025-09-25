# Key Vault using AVM
module "key_vault" {
  source  = "Azure/avm-res-keyvault-vault/azurerm"
  version = "~> 0.5"

  name                = "kv-${var.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  
  tenant_id = var.tenant_id
  
  sku_name = "standard"
  
  enabled_for_disk_encryption     = true
  enabled_for_deployment          = true
  enabled_for_template_deployment = true
  
  purge_protection_enabled   = false
  soft_delete_retention_days = 7
  
  network_acls = {
    default_action = "Allow"
    bypass         = "AzureServices"
  }

  # Enable legacy access policies
  legacy_access_policies_enabled = true
  
  legacy_access_policies = {
    "current_user" = {
      object_id = var.current_user_object_id
      
      key_permissions = [
        "Get", "List", "Create", "Delete", "Update", "Recover", "Backup", "Restore"
      ]
      
      secret_permissions = [
        "Get", "List", "Set", "Delete", "Recover", "Backup", "Restore"
      ]

      certificate_permissions = [
        "Get", "List", "Create", "Delete", "Update", "Recover", "Backup", "Restore"
      ]
    }
  }
}
