variable "location" {
  description = "The Azure region where resources are deployed. (Used for backward compatibility if only one region is needed)"
  type        = string
  default     = null # Optional for multi-region setups; can be omitted for single-region backward compatibility  
}

variable "resource_group_name" {
  description = "The name of the resource group. (Used for backward compatibility if only one resource group is needed)"
  type        = string
  default     = null
}

variable "resource_group_mode" {
  description = "Mode for handling the resource group. Use 'create' to create a new resource group, or 'import' to reference an existing one. (Used for backward compatibility if only one resource group is needed)"
  type        = string
  default     = "create"
}

variable "vnet_configs" {
  description = "Configuration for Virtual Networks (VNets). Each entry represents a VNet, including name, address space, and optional resource group/location overrides."
  type = map(object({
    name                = string
    address_space       = list(string)
    location            = string # Azure region for the VNet  
    resource_group_name = string # Resource group name for the VNet  
    resource_group_mode = string # Either 'create' or 'import'  
  }))
}

variable "route_table_configs" {
  description = "Configuration for Route Tables, including their routes. Each entry defines a route table and its associated routes."
  type = map(object({
    name = string
    routes = list(object({
      name                   = string
      address_prefix         = string
      next_hop_type          = string
      next_hop_in_ip_address = optional(string) # Optional for VirtualAppliance routes  
    }))
    location            = string # Azure region for the route table  
    resource_group_name = string # Resource group name for the route table  
  }))
}

variable "nsg_configs" {
  description = "Configuration for Network Security Groups (NSGs) and their rules. Each entry defines an NSG and its associated rules."
  type = map(object({
    name = string
    security_rules = list(object({
      name                         = string
      priority                     = number
      direction                    = string
      access                       = string
      protocol                     = string
      source_address_prefix        = string
      destination_address_prefix   = optional(string)       # Single string (optional)  
      destination_address_prefixes = optional(list(string)) # List of strings (optional)  
      source_port_range            = string
      destination_port_range       = string
    }))
    location            = string # Azure region for the NSG  
    resource_group_name = string # Resource group name for the NSG  
  }))
}

variable "assignments" {
  description = "Mapping of subnets to NSGs, Route Tables, and VNets. Each entry defines a subnet and its associations."
  type = map(object({
    name             = string           # Name of the subnet  
    address_prefixes = list(string)     # Address prefixes of the subnet  
    vnet_name        = string           # Name of the VNet to which this subnet belongs  
    route_table      = optional(string) # Name of the associated route table (null if none)  
    nsg              = optional(string) # Name of the associated NSG (null if none)  
    delegation = optional(object({      # Optional delegation block  
      name = string
      service_delegation = object({
        name    = string
        actions = optional(list(string)) # Optional actions for the delegation  
      })
    }))
  }))
}

variable "tags" {
  description = "A map of tags to apply to resources."
  type        = map(string)
  default     = {}
}

variable "dns_links" {
  description = "List of DNS zone to VNet links to create"
  type = list(object({
    name                    = string
    dns_zone_name           = string
    dns_zone_resource_group = string
    vnet_id                 = optional(string) # Full resource ID as fallback
    vnet_key                = optional(string) # Key from vnet_configs (preferred)
    registration_enabled    = optional(bool, false)
    tags                    = optional(map(string), {})
    cross_subscription      = optional(bool, false)
  }))
}

# Power Platform Enterprise Policy - Variables
# This file defines all configurable variables for the Power Platform VNet Injection policy

# Environment tag for resource identification and cost tracking
variable "environment" {
  description = "Deployment environment (e.g., dev, staging, prod) used for tagging and resource naming"
  type        = string
}

# Azure region where the enterprise policy will be created
variable "powerplatform_location" {
  description = "Azure region for resource deployment. Default is Canada region"
  type        = string
  default     = "Canada"
}

# Name of the Power Platform enterprise policy resource
variable "enterprise_policy_name" {
  description = "Name of the Power Platform enterprise policy resource"
  type        = string
}

# Type of enterprise policy being created
variable "policy_kind" {
  description = "Type of Power Platform enterprise policy. Options: 'Encryption', 'Identity', 'Lockbox', 'NetworkInjection', 'PrivateEndpoint'"
  type        = string
  default     = "NetworkInjection"
}

# Health monitoring status of the enterprise policy
variable "health_status" {
  description = "Initial health status of the enterprise policy. Typically 'Health' for properly configured policies"
  type        = string
  default     = "Health"
}

# Schema validation flag for the azapi_resource
variable "schema_validation_enabled" {
  description = "Enable or disable schema validation for the azapi_resource. Disable for preview APIs that may not have full schema support"
  type        = bool
  default     = false
}