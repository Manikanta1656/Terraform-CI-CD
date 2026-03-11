terraform {
  backend "azurerm" {
    resource_group_name  = "terraform-dev-backend-rg"
    storage_account_name = "terraformbackenddev1456"
    container_name       = "tfstate"
    key                  = "terraform-dev.tfstate"
  }
}