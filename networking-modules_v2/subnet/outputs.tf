output "id" {
  description = "The ID of the subnet"
  value       = azurerm_subnet.subnet.id
}

output "name" {
  description = "The name of the subnet"
  value       = azurerm_subnet.subnet.name
}

output "address_prefixes" {
  description = "The address prefixes of the subnet"
  value       = azurerm_subnet.subnet.address_prefixes
}

output "virtual_network_name" {
  description = "The virtual network name of the subnet"
  value       = azurerm_subnet.subnet.virtual_network_name
}

output "resource_group_name" {
  description = "The resource group name of the subnet"
  value       = azurerm_subnet.subnet.resource_group_name
}