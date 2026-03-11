locals {
  vnets = {
    test-vnet-01 = {
      vnet_name           = "test-vnet-01"
      address_space       = ["10.2.0.0/16"]
      location            = var.location
      resource_group_name = module.resource_group["test_rg_01"].name
      tags                = merge(var.tags, local.common_tags)
    }
  }
}