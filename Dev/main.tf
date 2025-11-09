# Create or import resource groups dynamically based on VNet configuration  
resource "azurerm_resource_group" "resource_groups" {
  for_each = { for k, v in var.vnet_configs : k => v if v.resource_group_mode == "create" }
  name     = each.value.resource_group_name
  location = each.value.location
}

data "azurerm_resource_group" "resource_groups" {
  for_each = { for k, v in var.vnet_configs : k => v if v.resource_group_mode == "import" }
  name     = each.value.resource_group_name

  # Critical: Make import wait for create to complete
  depends_on = [azurerm_resource_group.resource_groups]
}

# Dynamically determine the resource group IDs  
locals {
  resource_group_ids = merge(
    { for k, v in azurerm_resource_group.resource_groups : k => v.id },
    { for k, v in data.azurerm_resource_group.resource_groups : k => v.id }
  )
}

# Call VNet Module for each VNet  
module "vnets" {
  source              = "../networking-modules_v2/vnet"
  for_each            = var.vnet_configs
  name                = each.value.name
  address_space       = each.value.address_space
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  rg_id               = lookup(local.resource_group_ids, each.key, null)
  tags                = var.tags
  depends_on          = [azurerm_resource_group.resource_groups]
}

# Call Subnet Module  
module "subnets" {
  source               = "../networking-modules_v2/subnet"
  for_each             = var.assignments
  name                 = each.value.name
  address_prefixes     = each.value.address_prefixes
  virtual_network_name = module.vnets[each.value.vnet_name].name
  resource_group_name  = module.vnets[each.value.vnet_name].resource_group_name  
  delegation           = try(each.value.delegation, null)
  depends_on           = [module.vnets]
}

# Call Route Table Module  
module "route_tables" {
  source              = "../networking-modules_v2/route-table"
  for_each            = var.route_table_configs
  name                = each.value.name
  routes              = each.value.routes
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  tags                = var.tags

  # Ensure Route Tables wait for the resource groups to be created  
  depends_on = [
    azurerm_resource_group.resource_groups,
    data.azurerm_resource_group.resource_groups,
    module.subnets
  ]
}

# Call Route Table Assignments Module  
module "route_table_assignments" {
  source = "../networking-modules_v2/route-table-assignment"

  route_table_assignments = {
    for key, value in var.assignments :
    key => {
      subnet_id      = module.subnets[key].id
      route_table_id = module.route_tables[value.route_table].id
    } if value.route_table != null
  }
  depends_on = [module.subnets]
}

# Call NSG Module  
module "nsgs" {
  source              = "../networking-modules_v2/nsg"
  for_each            = var.nsg_configs
  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  security_rules      = each.value.security_rules
  tags                = var.tags

  # Ensure NSGs wait for the resource group to be created  
  depends_on = [
    azurerm_resource_group.resource_groups,
    data.azurerm_resource_group.resource_groups,
    module.subnets
  ]
}

# Call NSG Assignments Module  
module "nsg_assignments" {
  source = "../networking-modules_v2/nsg-assignment"

  nsg_assignments = {
    for key, value in var.assignments :
    key => {
      subnet_id = module.subnets[key].id
      nsg_id    = module.nsgs[value.nsg].id
    } if value.nsg != null
  }

  depends_on = [module.nsgs]
}

# Create Private DNS Zones VNet Links

# Local values to help with VNet ID construction
locals {
  # Get all VNet IDs from the module outputs
  vnet_ids = {
    for k, v in module.vnets : k => v.id
  }

  # Transform dns_links to use actual VNet IDs from created resources
  transformed_dns_links = [
    for link in var.dns_links : {
      name                    = link.name
      dns_zone_name           = link.dns_zone_name
      dns_zone_resource_group = link.dns_zone_resource_group
      vnet_id                 = local.vnet_ids[link.vnet_key]
      registration_enabled    = try(link.registration_enabled, false)
      tags                    = try(link.tags, {})
    }
  ]
}

# Data source to get hub subscription info (optional but recommended)
data "azurerm_subscription" "hub" {
  provider = azurerm.cross_sub
}

# Link VNet to Private DNS Zones using cross-subscription provider
module "private_dns_zone_link" {
  source = "../modules/vnet_dns_link"

  # Pass the cross-subscription provider configuration
  providers = {
    azurerm = azurerm.cross_sub # All operations in this module use the cross_sub provider
  }

  dns_links = local.transformed_dns_links

  depends_on = [
    module.vnets
  ]
}