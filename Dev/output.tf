# Output resource group information
output "resource_groups" {
  description = "Map of created and imported resource groups"
  value = merge(
    { for k, v in azurerm_resource_group.resource_groups : k => {
      id       = v.id
      name     = v.name
      location = v.location
      mode     = "created"
    } },
    { for k, v in data.azurerm_resource_group.resource_groups : k => {
      id       = v.id
      name     = v.name
      location = v.location
      mode     = "imported"
    } }
  )
}

# Output VNet information
output "virtual_networks" {
  description = "Map of created virtual networks"
  value = { for k, v in module.vnets : k => {
    id                  = v.id
    name                = v.name
    address_space       = v.address_space
    location            = v.location
    resource_group_name = v.resource_group_name
  } }
}

# Output subnet information
output "subnets" {
  description = "Map of created subnets"
  value = { for k, v in module.subnets : k => {
    id                   = v.id
    name                 = v.name
    address_prefixes     = v.address_prefixes
    virtual_network_name = v.virtual_network_name
    resource_group_name  = v.resource_group_name
  } }
}

# Output route table information
output "route_tables" {
  description = "Map of created route tables"
  value = { for k, v in module.route_tables : k => {
    id                  = v.id
    name                = v.name
    location            = v.location
    resource_group_name = v.resource_group_name
    route_names         = v.route_names
  } }
}

# Output route table assignments - CORRECTED
output "route_table_assignments" {
  description = "Map of route table to subnet assignments"
  value = { for k, v in module.route_table_assignments.assignments : k => {
    subnet_id      = v.subnet_id
    route_table_id = v.route_table_id
    id             = v.id
  } }
}

# Output NSG information
output "network_security_groups" {
  description = "Map of created network security groups"
  value = { for k, v in module.nsgs : k => {
    id                  = v.id
    name                = v.name
    location            = v.location
    resource_group_name = v.resource_group_name
    security_rule_names = v.security_rule_names
  } }
}

# Output NSG assignments 
output "nsg_assignments" {
  description = "Map of NSG to subnet assignments"
  value = { for k, v in module.nsg_assignments.assignments : k => {
    subnet_id = v.subnet_id
    nsg_id    = v.nsg_id
    id        = v.id
  } }
}

# Output DNS zone links
output "private_dns_zone_links" {
  description = "Map of Private DNS Zone link IDs"
  value       = module.private_dns_zone_link.link_ids
}

# Output DNS zone names
output "private_dns_zone_names" {
  description = "Map of Private DNS Zone names"
  value       = module.private_dns_zone_link.dns_zone_names
}

# Local values for convenient outputs
output "vnet_ids" {
  description = "Map of VNet IDs for easy reference"
  value       = local.vnet_ids
}

output "resource_group_ids" {
  description = "Map of resource group IDs for easy reference"
  value       = local.resource_group_ids
}

# Combined network topology output
output "network_topology" {
  description = "Combined network topology information"
  value = {
    vnets = { for k, v in module.vnets : k => {
      id        = v.id
      name      = v.name
      subnets   = { for sk, sv in module.subnets : sk => sv if sv.virtual_network_name == v.name }
      dns_links = [for link in module.private_dns_zone_link.dns_links : link if link.vnet_id == v.id]
    } }
    resource_groups = local.resource_group_ids
  }
}