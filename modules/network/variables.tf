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

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_address_prefixes" {
  description = "Map of subnet names to their address prefixes"
  type = object({
    default = list(string)
    vm      = list(string)
    aks     = list(string)
  })
  default = {
    default = ["10.0.1.0/24"]
    vm      = ["10.0.2.0/24"]
    aks     = ["10.0.3.0/24"]
  }
}
