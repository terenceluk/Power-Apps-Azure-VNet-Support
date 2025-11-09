output "nsg_assignment_ids" {
  description = "List of NSG assignment resource IDs"
  value       = [for assignment in azurerm_subnet_network_security_group_association.nsg_assignment : assignment.id]
}

output "assignments" {
  description = "Map of all NSG assignments with details"
  value = { for k, v in azurerm_subnet_network_security_group_association.nsg_assignment : k => {
    id        = v.id
    subnet_id = v.subnet_id
    nsg_id    = v.network_security_group_id
  } }
}

output "assignment_map" {
  description = "Map of assignment keys to resource IDs"
  value       = { for k, v in azurerm_subnet_network_security_group_association.nsg_assignment : k => v.id }
}