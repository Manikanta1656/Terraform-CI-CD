terraform {
  backend "azurerm" {
    resource_group_name  = "terraform-test-backend-rg"
    storage_account_name = "terraformbackendtest1456"
    container_name       = "tfstate"
    key                  = "terraform-test.tfstate"
  }
}