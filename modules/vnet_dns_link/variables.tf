variable "dns_links" {
  description = "List of DNS zone to VNet links to create"
  type = list(object({
    name                    = string
    dns_zone_name           = string
    dns_zone_resource_group = string
    vnet_id                 = string
    registration_enabled    = optional(bool, false)
    tags                    = optional(map(string), {})
  }))
}