# Power Platform Enterprise Policy - Main Configuration
# This file defines the primary resource configuration for VNet injection

# Power Platform Enterprise Policy resource using azapi provider
# This resource enables VNet injection for Power Platform services
resource "azapi_resource" "power_platform_enterprise_policy" {
  # API version for Power Platform enterprise policies (preview)
  type = "Microsoft.PowerPlatform/enterprisePolicies@2020-10-30-preview"

  # Name of the enterprise policy resource
  name = var.enterprise_policy_name

  # Parent resource ID - subscription and resource group scope
  parent_id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}"

  # Azure region for the policy resource
  location = var.location

  # Resource tags for organization and environment management
  tags = {
    Environment = var.environment
  }

  # Policy configuration body
  body = {
    properties = {
      # Health monitoring status
      healthStatus = var.health_status

      # Network injection configuration
      # Defines which VNETs are available to Power Platform services
      networkInjection = {
        virtualNetworks = var.virtual_networks
      }
    }

    # Policy type - NetworkInjection enables VNET connectivity
    kind = var.policy_kind
  }

  # Disable schema validation for preview APIs that may not have complete schemas
  schema_validation_enabled = var.schema_validation_enabled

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