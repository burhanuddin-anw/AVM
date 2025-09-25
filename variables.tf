variable "location" {
  description = "The Azure region for resources"
  type        = string
  default     = "UK South"
}

variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
  default     = "rg-avm"
}

variable "vm_admin_username" {
  description = "Admin username for the Windows VM"
  type        = string
  default     = "azureuser"
}

variable "vm_size" {
  description = "Size of the Windows VM"
  type        = string
  default     = "Standard_B2ms"
  validation {
    condition = contains([
      "Standard_B2s",
      "Standard_B2ms",
      "Standard_D2s_v3",
      "Standard_D2s_v4",
      "Standard_DS2_v2"
    ], var.vm_size)
    error_message = "VM size must be one of the available sizes: Standard_B2s, Standard_B2ms, Standard_D2s_v3, Standard_D2s_v4, Standard_DS2_v2."
  }
}

# Updated to use Windows 10 SKUs instead of Windows Server
variable "windows_10_sku" {
  description = "Windows 10 SKU for the VM"
  type        = string
  default     = "win10-21h2-pro"
  validation {
    condition = contains([
      "win10-21h2-pro",
      "win10-21h2-pro-g2", 
      "win10-22h2-pro",
      "win10-22h2-pro-g2"
    ], var.windows_10_sku)
    error_message = "Windows 10 SKU must be one of: win10-21h2-pro, win10-21h2-pro-g2, win10-22h2-pro, win10-22h2-pro-g2."
  }
}

variable "vm_disk_size_gb" {
  description = "OS disk size in GB for the Windows VM"
  type        = number
  default     = 128
  validation {
    condition     = var.vm_disk_size_gb >= 128
    error_message = "Windows VM disk size must be at least 128 GB."
  }
}

variable "aks_kubernetes_version" {
  description = "Kubernetes version for AKS cluster"
  type        = string
  default     = "1.31.10"
}

variable "aks_node_count" {
  description = "Number of nodes in the default AKS node pool"
  type        = number
  default     = 2
  validation {
    condition     = var.aks_node_count >= 1 && var.aks_node_count <= 10
    error_message = "AKS node count must be between 1 and 10."
  }
}

variable "aks_vm_size" {
  description = "VM size for AKS nodes"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "allowed_rdp_source_addresses" {
  description = "List of source IP addresses/ranges allowed for RDP access"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "key_vault_soft_delete_retention_days" {
  description = "Number of days to retain soft deleted items in Key Vault"
  type        = number
  default     = 7
  validation {
    condition     = var.key_vault_soft_delete_retention_days >= 7 && var.key_vault_soft_delete_retention_days <= 90
    error_message = "Key Vault soft delete retention days must be between 7 and 90."
  }
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_address_prefixes" {
  description = "Address prefixes for subnets"
  type = object({
    default = list(string)
    vm      = list(string)
    aks     = list(string)
    vm-sub  = list(string)
  })
  default = {
    default = ["10.0.1.0/24"]
    vm      = ["10.0.2.0/24"]
    aks     = ["10.0.3.0/24"]
    vm-sub  = ["10.0.4.0/24"]
  }
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Environment = "Development"
    Project     = "AVM-Infrastructure"
    ManagedBy   = "Terraform"
  }
}

# variable "vm_ssh_public_key" {
#   description = "SSH public key for the VM"
#   type        = string
#   default     = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDdNjyK/u1mVYZeZotMYBgp9KmWV/vL+jTJsUC5RCqvbdv+SyHFGJxZPlpx3dMkge3ar3k1SP/wDYgW4Phf5Pham7i1iBxumDs3VncdkxcCfuBvT9TCVCklR98ZQk4iDKmS34AeJQ8tkRCIvI0orVjNNPZfqF5ku3Kbb3pEVU37X+3XGBpLXFt1KW4rsJ3SynP1XnncJFkpGvvetOGzavIonwTKiiJo+IA0IrqyzJyzXi8soN4Anm+3kWNlho0vLOwOhOgh+0GQFZFgYyWaLXxOhwGJZiTYeFrffW/MlInOqgDNKGlN1w+NPq9u9DGBPx2RT8bnsdGdH3gEfJ+0rlFqQQqQcm2orFSFCreua8U1GQv5YMo6eqSwi+awYRGDL78O4yHrEsR48xPGfD/j0n5n/qtvIl55sdFgZnbyiI8NXNmIE8Cu9o8OUde0oI/ZWvlW9Y2Zsk0+uN98M7eVDxKiNbaaQWixPPyID64lQmhPS+m8Q3xmSmZM35ZeMd10I0= generated-by-azure"
# }