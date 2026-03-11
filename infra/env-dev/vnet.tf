locals {
  vnets = {
    dev-vnet-01 = {
      vnet_name           = "dev-vnet-01"
      address_space       = ["10.1.0.0/16"]
      location            = var.location
      resource_group_name = module.resource_group["dev_rg_01"].name
      tags                = merge(var.tags, local.common_tags)
    }
  }
}