output "id" {
  description = "The ID of the network security group"
  value       = azurerm_network_security_group.nsg.id
}

output "name" {
  description = "The name of the network security group"
  value       = azurerm_network_security_group.nsg.name
}

output "location" {
  description = "The location of the network security group"
  value       = azurerm_network_security_group.nsg.location
}

output "resource_group_name" {
  description = "The resource group name of the network security group"
  value       = azurerm_network_security_group.nsg.resource_group_name
}

# Remove security_rule_names if it doesn't exist, or add it:
output "security_rule_names" {
  description = "The names of security rules in the NSG"
  value       = [for rule in azurerm_network_security_group.nsg.security_rule : rule.name]
}