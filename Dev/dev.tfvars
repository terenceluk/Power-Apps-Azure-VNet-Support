# Tags  
tags = {
  terraform_managed = "true"
  WARNING           = "DO NOT MODIFY IN PORTAL"
  environment       = "dev"
  application       = "powerapps"
}

# VNet configurations (Canada Central and Canada East)  
vnet_configs = {
  contoso-dev-cc-powerp-app-vnet-int-vnet = {
    name                = "contoso-dev-cc-powerp-app-vnet-int-vnet"
    address_space       = ["10.224.31.0/25"]
    location            = "Canada Central"
    resource_group_name = "contoso-dev-cc-powerp-app-vnet-int-rg"
    resource_group_mode = "create"
  }
  contoso-dev-ce-powerp-app-vnet-int-vnet = {
    name                = "contoso-dev-ce-powerp-app-vnet-int-vnet"
    address_space       = ["10.224.31.128/25"]
    location            = "Canada East"
    resource_group_name = "contoso-dev-cc-powerp-app-vnet-int-rg"
    resource_group_mode = "import"
  }
}

# Route table configurations  
route_table_configs = {
  rt1_cc = {
    name                = "contoso-dev-cc-powerp-app-vnet-int-vnet-snet-rt"
    location            = "Canada Central"
    resource_group_name = "contoso-dev-cc-powerp-app-vnet-int-rg"
    routes = [
      {
        name                   = "AzureFirewallSubnet-udr"
        address_prefix         = "0.0.0.0/0"
        next_hop_type          = "VirtualAppliance"
        next_hop_in_ip_address = "10.224.253.4"
      },
      {
        name           = "contoso-dev-cc-powerp-app-vnet-int-vnet-snet-udr"
        address_prefix = "10.224.31.0/25"
        next_hop_type  = "VnetLocal"
      }
    ]
  }
  rt1_ce = {
    name                = "contoso-dev-ce-powerp-app-vnet-int-vnet-snet-rt"
    location            = "Canada East"
    resource_group_name = "contoso-dev-cc-powerp-app-vnet-int-rg"
    routes = [
      {
        name                   = "AzureFirewallSubnet-udr"
        address_prefix         = "0.0.0.0/0"
        next_hop_type          = "VirtualAppliance"
        next_hop_in_ip_address = "10.224.253.4"
      },
      {
        name           = "contoso-dev-ce-powerp-app-vnet-int-vnet-snet-udr"
        address_prefix = "10.224.31.128/25"
        next_hop_type  = "VnetLocal"
      }
    ]
  }
}

# NSG configurations  
nsg_configs = {
  nsg1_cc = {
    name                = "contoso-dev-cc-powerp-app-vnet-int-vnet-snet-nsg"
    location            = "Canada Central"
    resource_group_name = "contoso-dev-cc-powerp-app-vnet-int-rg"
    security_rules      = []
  }
  nsg1_ce = {
    name                = "contoso-dev-ce-powerp-app-vnet-int-vnet-snet-nsg"
    location            = "Canada East"
    resource_group_name = "contoso-dev-cc-powerp-app-vnet-int-rg"
    security_rules      = []
  }
}

# Subnet assignments  
assignments = {
  subnet1_cc = {
    name             = "contoso-dev-cc-powerp-app-vnet-int-vnet-snet"
    address_prefixes = ["10.224.31.0/25"]
    vnet_name        = "contoso-dev-cc-powerp-app-vnet-int-vnet"
    route_table      = "rt1_cc"
    nsg              = "nsg1_cc"
    delegation = {
      name = "delegation"
      service_delegation = {
        name    = "Microsoft.PowerPlatform/enterprisePolicies"
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  }
  subnet1_ce = {
    name             = "contoso-dev-ce-powerp-app-vnet-int-vnet-snet"
    address_prefixes = ["10.224.31.128/25"]
    vnet_name        = "contoso-dev-ce-powerp-app-vnet-int-vnet"
    route_table      = "rt1_ce"
    nsg              = "nsg1_ce"
    delegation = {
      name = "delegation"
      service_delegation = {
        name    = "Microsoft.PowerPlatform/enterprisePolicies"
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  }
}

# VNet Private DNS Zone Links
dns_links = [ # Canada Central
  {
    name                    = "contoso-dev-cc-powerp-app-vnet-int-vnet-privatelink.azurewebsites.net"
    dns_zone_name           = "privatelink.azurewebsites.net"
    dns_zone_resource_group = "contoso-prd-infra-hub-rg"
    vnet_key                = "contoso-dev-cc-powerp-app-vnet-int-vnet"
    registration_enabled    = false
    tags                    = { Environment = "dev" }
  },
  {
    name                    = "contoso-dev-cc-powerp-app-vnet-int-vnet-privatelink.blob.core.windows.net"
    dns_zone_name           = "privatelink.blob.core.windows.net"
    dns_zone_resource_group = "contoso-prd-infra-hub-rg"
    vnet_key                = "contoso-dev-cc-powerp-app-vnet-int-vnet"
    registration_enabled    = false
    tags                    = { Environment = "dev" }
  },
  {
    name                    = "contoso-dev-cc-powerp-app-vnet-int-vnet-privatelink.database.windows.net"
    dns_zone_name           = "privatelink.database.windows.net"
    dns_zone_resource_group = "contoso-prd-infra-hub-rg"
    vnet_key                = "contoso-dev-cc-powerp-app-vnet-int-vnet"
    registration_enabled    = false
    tags                    = { Environment = "dev" }
  },
  {
    name                    = "contoso-dev-cc-powerp-app-vnet-int-vnet-privatelink.documents.azure.com"
    dns_zone_name           = "privatelink.documents.azure.com"
    dns_zone_resource_group = "contoso-prd-infra-hub-rg"
    vnet_key                = "contoso-dev-cc-powerp-app-vnet-int-vnet"
    registration_enabled    = false
    tags                    = { Environment = "dev" }
  },
  {
    name                    = "contoso-dev-cc-powerp-app-vnet-int-vnet-privatelink.postgres.database.azure.com"
    dns_zone_name           = "privatelink.postgres.database.azure.com"
    dns_zone_resource_group = "contoso-prd-infra-hub-rg"
    vnet_key                = "contoso-dev-cc-powerp-app-vnet-int-vnet"
    registration_enabled    = false
    tags                    = { Environment = "dev" }
  },
  {
    name                    = "contoso-dev-cc-powerp-app-vnet-int-vnet-privatelink.vaultcore.azure.net"
    dns_zone_name           = "privatelink.vaultcore.azure.net"
    dns_zone_resource_group = "contoso-prd-infra-hub-rg"
    vnet_key                = "contoso-dev-cc-powerp-app-vnet-int-vnet"
    registration_enabled    = false
    tags                    = { Environment = "dev" }
  }, # Canada East
  {
    name                    = "contoso-dev-ce-powerp-app-vnet-int-vnet-privatelink.azurewebsites.net"
    dns_zone_name           = "privatelink.azurewebsites.net"
    dns_zone_resource_group = "contoso-prd-infra-hub-rg"
    vnet_key                = "contoso-dev-ce-powerp-app-vnet-int-vnet"
    registration_enabled    = false
    tags                    = { Environment = "dev" }
  },
  {
    name                    = "contoso-dev-ce-powerp-app-vnet-int-vnet-privatelink.blob.core.windows.net"
    dns_zone_name           = "privatelink.blob.core.windows.net"
    dns_zone_resource_group = "contoso-prd-infra-hub-rg"
    vnet_key                = "contoso-dev-ce-powerp-app-vnet-int-vnet"
    registration_enabled    = false
    tags                    = { Environment = "dev" }
  },
  {
    name                    = "contoso-dev-ce-powerp-app-vnet-int-vnet-privatelink.database.windows.net"
    dns_zone_name           = "privatelink.database.windows.net"
    dns_zone_resource_group = "contoso-prd-infra-hub-rg"
    vnet_key                = "contoso-dev-ce-powerp-app-vnet-int-vnet"
    registration_enabled    = false
    tags                    = { Environment = "dev" }
  },
  {
    name                    = "contoso-dev-ce-powerp-app-vnet-int-vnet-privatelink.documents.azure.com"
    dns_zone_name           = "privatelink.documents.azure.com"
    dns_zone_resource_group = "contoso-prd-infra-hub-rg"
    vnet_key                = "contoso-dev-ce-powerp-app-vnet-int-vnet"
    registration_enabled    = false
    tags                    = { Environment = "dev" }
  },
  {
    name                    = "contoso-dev-ce-powerp-app-vnet-int-vnet-privatelink.postgres.database.azure.com"
    dns_zone_name           = "privatelink.postgres.database.azure.com"
    dns_zone_resource_group = "contoso-prd-infra-hub-rg"
    vnet_key                = "contoso-dev-ce-powerp-app-vnet-int-vnet"
    registration_enabled    = false
    tags                    = { Environment = "dev" }
  },
  {
    name                    = "contoso-dev-ce-powerp-app-vnet-int-vnet-privatelink.vaultcore.azure.net"
    dns_zone_name           = "privatelink.vaultcore.azure.net"
    dns_zone_resource_group = "contoso-prd-infra-hub-rg"
    vnet_key                = "contoso-dev-ce-powerp-app-vnet-int-vnet"
    registration_enabled    = false
    tags                    = { Environment = "dev" }
  }
]

# Environment identifier for tagging and resource naming
environment = "dev"

# Azure region for development resources
powerplatform_location = "Canada"

# Name of the enterprise policy in development environment
enterprise_policy_name = "Power-Platform-Dev-VNet-Injection-Enterprise-Policy"

# Policy type - Network Injection for VNET connectivity
policy_kind = "NetworkInjection"

# Initial health status - indicates policy is properly configured
health_status = "Undertermined"

# Disable schema validation for preview API version
schema_validation_enabled = false