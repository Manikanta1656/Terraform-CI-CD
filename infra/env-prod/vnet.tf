locals {
  vnets = {
    prod-vnet-01 = {
      vnet_name           = "prod-vnet-01"
      address_space       = ["10.3.0.0/16"]
      location            = var.location
      resource_group_name = module.resource_group["prod_rg_01"].name
      tags                = merge(var.tags, local.common_tags)
    }
  }
}