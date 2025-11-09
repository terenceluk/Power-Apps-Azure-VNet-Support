resource "azapi_resource" "Power-Platform-Dev-VNet-Injection-Enterprise-Policy" {
  type = "Microsoft.PowerPlatform/enterprisePolicies@2020-10-30-preview"
  name = "Power-Platform-Dev-VNet-Injection-Enterprise-Policy"
  parent_id = "/subscriptions/xxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx/resourceGroups/contoso-dev-cc-powerp-app-vnet-int-rg"
  location = "Canada"
  tags = { Environment = "dev" }
  body = {
    properties = {
      healthStatus = "Undetermined"
      networkInjection = {
        virtualNetworks = [
          {
            id = "/subscriptions/xxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx/resourceGroups/contoso-dev-cc-powerp-app-vnet-int-rg/providers/Microsoft.Network/virtualNetworks/contoso-dev-cc-powerp-app-vnet-int-vnet"
            subnet = {
              name = "contoso-dev-cc-powerp-app-vnet-int-vnet-snet"
            }
          },
          {
            id = "/subscriptions/xxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx/resourceGroups/contoso-dev-cc-powerp-app-vnet-int-rg/providers/Microsoft.Network/virtualNetworks/contoso-dev-ce-powerp-app-vnet-int-vnet"
            subnet = {
              name = "contoso-dev-ce-powerp-app-vnet-int-vnet-snet"
            }
          }
        ]
      }
    }
    ## "Encryption", "Identity", "Lockbox", "NetworkInjection", "PrivateEndpoint"
    kind = "NetworkInjection"
  }
  schema_validation_enabled = false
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