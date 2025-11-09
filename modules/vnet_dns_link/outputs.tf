output "link_ids" {
  description = "Map of DNS zone link names to their IDs"
  value = {
    for k, v in azurerm_private_dns_zone_virtual_network_link.vnet_link : k => v.id
  }
}

output "dns_zone_names" {
  description = "Map of DNS zone names retrieved"
  value = {
    for k, v in data.azurerm_private_dns_zone.dns_zone : k => v.name
  }
}

# Add the missing dns_links output:
output "dns_links" {
  description = "Map of all DNS zone links with details"
  value = { for k, v in azurerm_private_dns_zone_virtual_network_link.vnet_link : k => {
    id                   = v.id
    name                 = v.name
    dns_zone_name        = v.private_dns_zone_name
    vnet_id              = v.virtual_network_id
    registration_enabled = v.registration_enabled
    resource_group_name  = v.resource_group_name
  } }
}