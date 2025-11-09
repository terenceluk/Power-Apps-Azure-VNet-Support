# Development Environment Configuration
# This file contains environment-specific values for the development deployment

# Development subscription ID
subscription_id = "xxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

# Resource Group for development Power Platform resources
resource_group_name = "contoso-dev-cc-powerp-app-vnet-int-rg"

# Environment identifier for tagging and resource naming
environment = "dev"

# Azure region for development resources
location = "Canada"

# Name of the enterprise policy in development environment
enterprise_policy_name = "Power-Platform-Dev-VNet-Injection-Enterprise-Policy"

# Virtual Networks for development environment network injection
# These VNETs will be available to Power Platform services
virtual_networks = [
  {
    # First development virtual network for connectivity
    id = "/subscriptions/xxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx/resourceGroups/contoso-dev-cc-powerp-app-vnet-int-rg/providers/Microsoft.Network/virtualNetworks/contoso-dev-cc-powerp-app-vnet-int-vnet"
    subnet = {
      name = "contoso-dev-cc-powerp-app-vnet-int-vnet-snet"
    }
  },
  {
    # Second development virtual network for additional connectivity
    id = "/subscriptions/xxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx/resourceGroups/contoso-dev-cc-powerp-app-vnet-int-rg/providers/Microsoft.Network/virtualNetworks/contoso-dev-ce-powerp-app-vnet-int-vnet"
    subnet = {
      name = "contoso-dev-ce-powerp-app-vnet-int-vnet-snet"
    }
  }
]

# Policy type - Network Injection for VNET connectivity
policy_kind = "NetworkInjection"

# Initial health status - indicates policy is properly configured
health_status = "Undertermined"

# Disable schema validation for preview API version
schema_validation_enabled = false