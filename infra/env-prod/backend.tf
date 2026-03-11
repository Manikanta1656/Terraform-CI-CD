terraform {
  backend "azurerm" {
    resource_group_name  = "terraform-prod-backend-rg"
    storage_account_name = "terraformbackendprod1456"
    container_name       = "tfstate"
    key                  = "terraform-prod.tfstate"
  }
}