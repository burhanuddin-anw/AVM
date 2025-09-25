# AKS Cluster using AVM
module "aks" {
  source  = "Azure/avm-res-containerservice-managedcluster/azurerm"
  version = "~> 0.2"

  name                = "aks-${var.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name

  dns_prefix         = "aks-${var.suffix}"
  kubernetes_version = "1.31.10"
  sku_tier          = "Premium"

  managed_identities = {
    system_assigned = true
  }

  default_node_pool = {
    name           = "default"
    vm_size        = "Standard_D2s_v3"
    node_count     = 2
    vnet_subnet_id = var.aks_subnet_id
  }

  network_profile = {
    network_plugin      = "azure"
    network_policy      = "azure"
    service_cidr        = "172.16.0.0/16"    # Changed to avoid conflict
    dns_service_ip      = "172.16.0.10"      # Must be within service_cidr range
  }
  
  # Explicitly enable local accounts since AAD is not used
  local_account_disabled = false
}
