# Data source for private DNS zones
data "azurerm_private_dns_zone" "dns_zone" {
  for_each = {
    for link in var.dns_links : link.name => link
  }

  name                = each.value.dns_zone_name
  resource_group_name = each.value.dns_zone_resource_group
}

# Create DNS zone virtual network links
resource "azurerm_private_dns_zone_virtual_network_link" "vnet_link" {
  for_each = {
    for link in var.dns_links : link.name => link
  }

  name                  = each.value.name
  resource_group_name   = each.value.dns_zone_resource_group
  private_dns_zone_name = data.azurerm_private_dns_zone.dns_zone[each.key].name
  virtual_network_id    = each.value.vnet_id
  registration_enabled  = try(each.value.registration_enabled, false)
  tags                  = try(each.value.tags, {})

  lifecycle {
    precondition {
      condition     = can(regex("^/subscriptions/", each.value.vnet_id))
      error_message = "VNet ID must be a full resource ID."
    }
  }
}