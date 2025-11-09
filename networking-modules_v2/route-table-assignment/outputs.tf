output "assignments" {
  description = "Map of all route table assignments"
  value = { for k, v in azurerm_subnet_route_table_association.route_table_assignment : k => {
    subnet_id      = v.subnet_id
    route_table_id = v.route_table_id
    id             = v.id
  } }
}

output "assignment_ids" {
  description = "Map of route table assignment IDs"
  value       = { for k, v in azurerm_subnet_route_table_association.route_table_assignment : k => v.id }
}

output "subnet_ids" {
  description = "Map of subnet IDs in the assignments"
  value       = { for k, v in azurerm_subnet_route_table_association.route_table_assignment : k => v.subnet_id }
}

output "route_table_ids" {
  description = "Map of route table IDs in the assignments"
  value       = { for k, v in azurerm_subnet_route_table_association.route_table_assignment : k => v.route_table_id }
}