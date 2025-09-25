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

variable "function_subnet_id" {
  description = "ID of the subnet for the Function App"
  type        = string
}
