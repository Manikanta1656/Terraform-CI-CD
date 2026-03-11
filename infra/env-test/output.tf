# env-prod/outputs.tf
output "resource_group_name" {
  description = "The name of the provisioned resource group"
  value       = { for k, v in module.resource_group : k => v.name }
}

output "vnet_name" {
  description = "The name of the provisioned virtual network"
  value       = { for k, v in module.vnet1 : k => v.name }
}

output "vnet_address_space" {
  description = "The address space of the virtual network"
  value       = { for k, v in module.vnet1 : k => v.address_space }
}