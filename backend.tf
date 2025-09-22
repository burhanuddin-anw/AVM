terraform {
  backend "azurerm" {
    resource_group_name  = "rg-avm-sk"
    storage_account_name = "statefileavm"
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
  }
}
