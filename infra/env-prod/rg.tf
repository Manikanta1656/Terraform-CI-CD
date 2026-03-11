locals {
  resource_groups = {
    prod_rg_01 = {
      resource_group_name = "prod-rg-01"
      location            = var.location
      tags                = merge(var.tags, local.common_tags)
    }
  }
}