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

variable "aks_subnet_id" {
  description = "ID of the subnet for AKS nodes"
  type        = string
}
