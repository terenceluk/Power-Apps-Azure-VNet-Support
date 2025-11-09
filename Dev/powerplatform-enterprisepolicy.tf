# Power Platform Enterprise Policy - Main Configuration
# This file defines the primary resource configuration for VNet injection

# data "azurerm_client_config" "current" {}

# Power Platform Enterprise Policy resource using azapi provider
# This resource enables VNet injection for Power Platform services
resource "azapi_resource" "power_platform_enterprise_policy" {
  # API version for Power Platform enterprise policies (preview)
  type = "Microsoft.PowerPlatform/enterprisePolicies@2020-10-30-preview"

  # Name of the enterprise policy resource
  name = var.enterprise_policy_name

  # Parent resource ID - subscription and resource group scope
  parent_id = azurerm_resource_group.resource_groups["contoso-dev-cc-powerp-app-vnet-int-vnet"].id
  # parent_id = "/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/${module.vnets["contoso-dev-cc-powerp-app-vnet-int-vnet"].resource_group_name}" <-- alternative creation of input for parent_id, uncomment top: data "azurerm_client_config" "current" {}
  
  # Azure region for the policy resource
  location = var.powerplatform_location

  # Resource tags for organization and environment management
  tags = var.tags

  # Policy configuration body
  body = {
    properties = {
      # Health monitoring status
      healthStatus = var.health_status

      # Network injection configuration
      # Defines which VNETs are available to Power Platform services
      networkInjection = {
        virtualNetworks = [
          {
            id = module.vnets["contoso-dev-cc-powerp-app-vnet-int-vnet"].id
            subnet = {
              name = module.subnets["subnet1_cc"].name
            }
          },
          {
            id = module.vnets["contoso-dev-ce-powerp-app-vnet-int-vnet"].id
            subnet = {
              name = module.subnets["subnet1_ce"].name
            }
          }
        ]
      }
    }

    # Policy type - NetworkInjection enables VNET connectivity
    kind = var.policy_kind
  }

  # Disable schema validation for preview APIs that may not have complete schemas
  schema_validation_enabled = var.schema_validation_enabled

  depends_on = [
    azurerm_resource_group.resource_groups,
    module.vnets,
    module.subnets,
    module.route_tables,
    module.route_table_assignments,
    module.nsgs,
    module.nsg_assignments,
    module.private_dns_zone_link
  ]

  # Lifecycle configuration to prevent unintended changes
  lifecycle {
    # Ignore changes to automatically created tags (like 'created' timestamp)
    # This prevents drift detection on system-managed tags
    ignore_changes = [
      tags.created,
      body.properties.healthStatus,
      body.properties.systemId
    ]
  }
}