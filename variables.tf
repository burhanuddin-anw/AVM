variable "location" {
  description = "The Azure region for all resources"
  type        = string
  default     = "UK South"
}

variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
  default     = "rg-avm"
}

variable "suffix" {
  description = "Random suffix for resource names"
  type        = string
  default = "test"
}

# VM Configuration
variable "vm_admin_username" {
  description = "Admin username for Windows VM"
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
    error_message = "VM size must be one of: Standard_B2s, Standard_B2ms, Standard_D2s_v3, Standard_D2s_v4, Standard_DS2_v2"
  }
}

variable "windows_10_sku" {
  description = "Windows 10 SKU for the VM"
  type        = string
  default     = "win10-22h2-pro-g2"
  validation {
    condition = contains([
      "win10-21h2-pro",
      "win10-21h2-pro-g2",
      "win10-22h2-pro",
      "win10-22h2-pro-g2"
    ], var.windows_10_sku)
    error_message = "Windows 10 SKU must be one of: win10-21h2-pro, win10-21h2-pro-g2, win10-22h2-pro, win10-22h2-pro-g2"
  }
}

variable "vm_disk_size_gb" {
  description = "OS disk size in GB for Windows VM"
  type        = number
  default     = 128
  validation {
    condition     = var.vm_disk_size_gb >= 128
    error_message = "Windows VM disk size must be at least 128 GB"
  }
}

# Linux VM Configuration
variable "linux_vm_admin_username" {
  description = "Admin username for Linux VM"
  type        = string
  default     = "azureuser"
}

variable "linux_vm_ssh_public_key" {
  description = "SSH public key for the Linux VM in the format: 'ssh-rsa AAAAB3... shaiksohail55149@gmail.com'"
  type        = string
  default     = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCdPzF/7FaQ45g34Zrz6I5HK4RzP9pI740WIzfeTevgnHjvXiv1aRf+0/wLDRj3zi914jnFdN8N8FAebz/7V54gA3SVzZ6DNtlYDwpIMNT8HcVsedV7KyEX91Kv0X+xICWEiS2lw0NBxWTJtmwh5omdeiU2jaB5qIWHDtQ5EKcyK83r4kS2QDfrfZT6EPOrrJLKBWq0+zV54HNF6UW3if9BbYEVCDOuECRQXZw+ylCTKtOsUHB8yXQsgKJHAYbvzu1rwvyyLKq0h0F9NBYOFW05+nbBpGhthHhMyL/8TIxrY3gzAKEkpGWi10IO629SGakv7rY5Emx0xpzKY0PE2JLHHEU3K+K5IWJkY62noeL6l2TuLymfiomzUf6x2vUmTdy9hYUWW2FznehuAj9BDI14ca93IKGgtDL5nvSUlR7VC7zfLcDqynPKNYCDmS3F1lNe9wiD/5Mmz2JT1KtbzeXhyrdTBl7nwGLaOpUzLmnxJkdlk8tBbBgtA5BlPfCgAqDmLp0hW1Pft3RyY7uFcfgoUv5/ZOLG4vt/clW34PoAxVpNKWKtfJF8D9aVllGeplIaShj5RVO2uA2WyZ7lDF5lUrbz0MVXrm8q+3NShATYqU/ug9PoyiqMQ7e1CVKCOqDPw+sHEgcv0iMEbn8HKbZUQ0WlzpsHbcLwJguwJSee1w== shaiksohail55149@gmail.com"
}

variable "linux_vm_size" {
  description = "Size of the Linux VM"
  type        = string
  default     = "Standard_B2s"
  validation {
    condition = contains([
      "Standard_B1s",
      "Standard_B1ms",
      "Standard_B2s",
      "Standard_B2ms",
      "Standard_D2s_v3"
    ], var.linux_vm_size)
    error_message = "Linux VM size must be one of: Standard_B1s, Standard_B1ms, Standard_B2s, Standard_B2ms, Standard_D2s_v3"
  }
}

variable "linux_vm_disk_size_gb" {
  description = "OS disk size in GB for Linux VM"
  type        = number
  default     = 30
  validation {
    condition     = var.linux_vm_disk_size_gb >= 30
    error_message = "Linux VM disk size must be at least 30 GB"
  }
}

# AKS Configuration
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
    error_message = "AKS node count must be between 1 and 10"
  }
}

variable "aks_vm_size" {
  description = "VM size for AKS nodes"
  type        = string
  default     = "Standard_D2s_v3"
}

# Network Configuration
variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_address_prefixes" {
  description = "Address prefixes for subnets"
  type = object({
    default    = list(string)
    aks        = list(string)
    windows_vm = list(string)
    linux_vm   = list(string)
    # vm_sub     = list(string)
    #  vm         = list(string)
  })
  default = {
    default    = ["10.0.1.0/24"]
    windows_vm = ["10.0.2.0/24"]
    linux_vm   = ["10.0.3.0/24"]
    aks        = ["10.0.4.0/24"]
    # vm_sub     = ["10.0.4.0/24"]
    # vm         = ["10.0.2.0/24"]
    
  }
}

variable "allowed_rdp_source_addresses" {
  description = "List of source IP addresses/ranges allowed for RDP access"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

# Key Vault Configuration
variable "key_vault_soft_delete_retention_days" {
  description = "Number of days to retain soft deleted items in Key Vault"
  type        = number
  default     = 7
  validation {
    condition     = var.key_vault_soft_delete_retention_days >= 7 && var.key_vault_soft_delete_retention_days <= 90
    error_message = "Key Vault soft delete retention days must be between 7 and 90"
  }
}

# Tags
variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Environment = "Development"
    Project     = "AVM-Infrastructure"
    ManagedBy   = "Terraform"
  }
}

# variable "windows_vm_subnet_id" {
#   description = "The ID of the Windows VM subnet"
#   type        = string
# }

# variable "linux_vm_subnet_id" {
#   description = "The ID of the Linux VM subnet"
#   type        = string
# }

# variable "windows_nsg_id" {
#   description = "The ID of the Network Security Group for Windows VM"
#   type        = string
# }

# variable "linux_nsg_id" {
#   description = "The ID of the Network Security Group for Linux VM"
#   type        = string
# }









# variable "tenant_id" {
#   description = "The Azure AD tenant ID for Key Vault access"
#   type        = string
# }

# variable "current_user_object_id" {
#   description = "Object ID of the current user for Key Vault access"
#   type        = string
# }