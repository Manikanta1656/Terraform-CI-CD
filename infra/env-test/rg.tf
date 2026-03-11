locals {
  resource_groups = {
    test_rg_01 = {
      resource_group_name = "test-rg-01"
      location            = var.location
      tags                = merge(var.tags, local.common_tags)
    }
  }
}