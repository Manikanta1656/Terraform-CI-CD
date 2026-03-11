locals {
  resource_groups = {
    dev_rg_01 = {
      resource_group_name = "dev-rg-01"
      location            = var.location
      tags                = merge(var.tags, local.common_tags)
    }
  }
}