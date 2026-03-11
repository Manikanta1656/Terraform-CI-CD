output "id" {
  description = "The ID of the virtual network"
  value       = azurerm_virtual_network.vnet.id
}

output "name" {
  description = "The name of the virtual network"
  value       = azurerm_virtual_network.vnet.name
}

output "location" {
  description = "The location of the virtual network"
  value       = azurerm_virtual_network.vnet.location
}

output "address_space" {
  description = "The address space of the virtual network"
  value       = azurerm_virtual_network.vnet.address_space
}

output "subnet_ids" {
  description = "The IDs of the subnets in the virtual network"
  value       = azurerm_virtual_network.vnet.subnet_ids
}
