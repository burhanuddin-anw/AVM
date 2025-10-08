# These variables are passed from the root module
variable "location" {}
variable "resource_group_name" {}
variable "suffix" {}
variable "tags" {}
variable "vnet_address_space" {}

variable "subnet_address_prefixes" {
  description = "Map of subnet names to their address prefixes"
  type = map(list(string))
  default = {
    default    = ["10.0.1.0/24"]
    windows_vm = ["10.0.2.0/24"]
    linux_vm   = ["10.0.3.0/24"]
    aks        = ["10.0.4.0/24"]

        # vm         = ["10.0.2.0/24"]  # Added required "vm" subnet
    # vm_sub     = ["10.0.3.0/24"]
  }
}
# Network Security Group Rules
variable "allowed_rdp_source_addresses" {
  description = "List of source IP addresses/ranges allowed for RDP access"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
# Add to modules/network/variables.tf
variable "allowed_ssh_source_addresses" {
  description = "List of source IP addresses/ranges allowed for SSH access"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "allowed_http_source_addresses" {
  description = "List of source IP addresses/ranges allowed for HTTP access"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "allowed_https_source_addresses" {
  description = "List of source IP addresses/ranges allowed for HTTPS access"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}