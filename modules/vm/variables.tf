# These variables are passed from the root module
variable "location" {}
variable "resource_group_name" {}
variable "suffix" {}
variable "tags" {}

# VM Configuration
variable "vm_admin_username" {}
variable "vm_size" {}
variable "windows_10_sku" {}
variable "vm_disk_size_gb" {}

# Linux VM Configuration
variable "linux_vm_admin_username" {}
variable "linux_vm_ssh_public_key" {}
variable "linux_vm_size" {}
variable "linux_vm_disk_size_gb" {}

# Network Configuration
variable "windows_vm_subnet_id" {
  description = "ID of the subnet for Windows VMs"
  type        = string
}

variable "linux_vm_subnet_id" {
  description = "ID of the subnet for Linux VMs"
  type        = string
}

variable "windows_nsg_id" {
  description = "ID of the Network Security Group for Windows VM"
  type        = string
}

variable "windows_vm_public_ip_id" {
  description = "ID of the Public IP for Windows VM"
  type        = string
}

variable "linux_vm_public_ip_id" {
  description = "ID of the Public IP for Linux VM"
  type        = string
}

variable "linux_nsg_id" {
  description = "ID of the Network Security Group for Linux VM"
  type        = string
}

# Key Vault Configuration
variable "key_vault_id" {
  description = "The ID of the Key Vault to store the VM admin password"
  type        = string
}

variable "key_vault_name" {
  description = "The name of the Key Vault"
  type        = string
}
