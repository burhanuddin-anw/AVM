output "vnet_id" {
  description = "The ID of the virtual network"
  value       = azurerm_virtual_network.main.id
}

output "vnet_name" {
  description = "The name of the virtual network"
  value       = azurerm_virtual_network.main.name
}

output "subnet_ids" {
  description = "Map of subnet names to their IDs"
  value = {
    default = azurerm_subnet.default.id
    vm      = azurerm_subnet.vm_subnet.id
    aks     = azurerm_subnet.aks.id
  }
}

output "public_ip_id" {
  description = "The ID of the public IP address"
  value       = azurerm_public_ip.vm_public_ip.id
}

output "public_ip_address" {
  description = "The public IP address"
  value       = azurerm_public_ip.vm_public_ip.ip_address
}
