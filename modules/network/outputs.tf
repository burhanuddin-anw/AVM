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
    windows_vm = azurerm_subnet.windows_vm_subnet.id
    linux_vm  = azurerm_subnet.linux_vm_subnet.id
    aks      = azurerm_subnet.aks.id
  }
}

# Subnet IDs as individual outputs for easier reference
output "default_subnet_id" {
  description = "The ID of the default subnet"
  value       = azurerm_subnet.default.id
}

output "windows_vm_subnet_id" {
  description = "The ID of the Windows VM subnet"
  value       = azurerm_subnet.windows_vm_subnet.id
}

output "linux_vm_subnet_id" {
  description = "The ID of the Linux VM subnet"
  value       = azurerm_subnet.linux_vm_subnet.id
}

output "aks_subnet_id" {
  description = "The ID of the AKS subnet"
  value       = azurerm_subnet.aks.id
}

# NSG Outputs
output "windows_nsg_id" {
  description = "The ID of the Windows VM Network Security Group"
  value       = azurerm_network_security_group.windows_vm_nsg.id
}

output "linux_nsg_id" {
  description = "The ID of the Linux VM Network Security Group"
  value       = azurerm_network_security_group.linux_vm_nsg.id
}

# Public IP Outputs
output "windows_vm_public_ip_id" {
  description = "The ID of the Windows VM's public IP address"
  value       = azurerm_public_ip.windows_vm_public_ip.id
}

output "linux_vm_public_ip_id" {
  description = "The ID of the Linux VM's public IP address"
  value       = azurerm_public_ip.linux_vm_public_ip.id
}

output "windows_vm_public_ip" {
  description = "The public IP address of the Windows VM"
  value       = azurerm_public_ip.windows_vm_public_ip.ip_address
}

output "linux_vm_public_ip" {
  description = "The public IP address of the Linux VM"
  value       = azurerm_public_ip.linux_vm_public_ip.ip_address
}