# Storage Account for Function App
module "storage_account" {
  source  = "Azure/avm-res-storage-storageaccount/azurerm"
  version = "~> 0.3"

  name                = "st${var.suffix}"
  resource_group_name = var.resource_group_name
  location            = var.location

  account_tier                      = "Standard"
  account_replication_type          = "LRS"
  account_kind                      = "StorageV2"
  shared_access_key_enabled         = true
  default_to_oauth_authentication   = false
  public_network_access_enabled     = true
  min_tls_version                   = "TLS1_2"
  allow_nested_items_to_be_public   = false
  cross_tenant_replication_enabled  = false

  # Network rules to allow necessary access
  network_rules = {
    default_action = "Allow"
    bypass         = ["AzureServices", "Metrics", "Logging"]
    ip_rules       = []
    virtual_network_subnet_ids = [
      var.function_subnet_id
    ]
  }

  # Enable blob services and set up CORS
  blob_properties = {
    cors_rule = [
      {
        allowed_headers    = ["*"]
        allowed_methods    = ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
        allowed_origins    = ["*"]
        exposed_headers    = ["*"]
        max_age_in_seconds = 3600
      }
    ]
  }
}

# App Service Plan (Consumption) for Function App
module "service_plan" {
  source  = "Azure/avm-res-web-serverfarm/azurerm"
  version = "~> 0.3"

  name                = "asp-${var.suffix}"
  resource_group_name = var.resource_group_name
  location            = var.location

  sku_name = "B1"  # Basic B1 plan which supports worker_count
  os_type  = "Windows"
  worker_count = 1  # Set to minimum required worker count
  zone_balancing_enabled = false  # Disable zone balancing for B1 SKU
}

# Function App
module "function_app" {
  source  = "Azure/avm-res-web-site/azurerm"
  version = "~> 0.3"

  name                = "func-${var.suffix}"
  resource_group_name = var.resource_group_name
  location            = var.location

  kind     = "functionapp"
  os_type  = "Windows"
  https_only = true

  service_plan_resource_id = module.service_plan.resource.id
  storage_account_name     = module.storage_account.name
  storage_account_access_key = module.storage_account.resource.primary_access_key

  # Add VNet integration
  virtual_network_subnet_id = var.function_subnet_id

  app_settings = {
    FUNCTIONS_WORKER_RUNTIME       = "dotnet"
    WEBSITE_RUN_FROM_PACKAGE       = "1"
    AzureWebJobsStorage            = module.storage_account.resource.primary_connection_string
    WEBSITE_CONTENTAZUREFILECONNECTIONSTRING = module.storage_account.resource.primary_connection_string
    WEBSITE_CONTENTSHARE          = "function-content"
    WEBSITE_VNET_ROUTE_ALL        = "1"  # Route all traffic through VNet
  }

  site_config = {
    application_stack = {
      "default" = {
        dotnet_version = "v6.0"
      }
    }
    vnet_route_all_enabled = true  # Enable VNet routing
  }
}
