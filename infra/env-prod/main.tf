module "resource_group" {
  source              = "../../modules/rg"
  for_each            = local.resource_groups
  location            = lookup(each.value, "location", var.location)
  tags                = lookup(each.value, "tags", {})
  resource_group_name = lookup(each.value, "resource_group_name", "")
}

module "vnet1" {
  source   = "../../modules/vnet"
  for_each = local.vnets

  vnet_name           = lookup(each.value, "vnet_name", "")
  address_space       = lookup(each.value, "address_space", [])
  location            = lookup(each.value, "location", var.location)
  resource_group_name = lookup(each.value, "resource_group_name", "")
  tags                = lookup(each.value, "tags", {})
}