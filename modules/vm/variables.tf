variable "location" {
  description = "The Azure region where resources will be created"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "suffix" {
  description = "Random suffix for resource names"
  type        = string
}

variable "vm_admin_username" {
  description = "Admin username for the VM"
  type        = string
  default     = "adminuser"
}

variable "vm_size" {
  description = "Size of the VM"
  type        = string
  default     = "Standard_DS1_v2"
}

variable "windows_10_sku" {
  description = "SKU for Windows 10"
  type        = string
  default     = "win10-22h2-pro-g2"
}

variable "vm_disk_size_gb" {
  description = "Size of the OS disk in GB"
  type        = number
  default     = 127
}

variable "key_vault_id" {
  description = "ID of the Key Vault to store VM password"
  type        = string
}

variable "vm_subnet_id" {
  description = "ID of the subnet for the VM"
  type        = string
}

variable "public_ip_id" {
  description = "ID of the public IP address for the VM"
  type        = string
}
