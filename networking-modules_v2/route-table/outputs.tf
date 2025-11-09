output "id" {
  description = "The ID of the route table"
  value       = azurerm_route_table.route_table.id
}

output "name" {
  description = "The name of the route table"
  value       = azurerm_route_table.route_table.name
}

output "location" {
  description = "The location of the route table"
  value       = azurerm_route_table.route_table.location
}

output "resource_group_name" {
  description = "The resource group name of the route table"
  value       = azurerm_route_table.route_table.resource_group_name
}

# Remove route_names if it doesn't exist, or add it:
output "route_names" {
  description = "The names of routes in the route table"
  value       = [for route in azurerm_route_table.route_table.route : route.name]
}