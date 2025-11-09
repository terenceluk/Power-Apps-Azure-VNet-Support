# Power Platform Enterprise Policy - Variables
# This file defines all configurable variables for the Power Platform VNet Injection policy

# Azure Subscription ID where resources will be deployed
variable "subscription_id" {
  description = "Azure subscription ID for resource deployment"
  type        = string
}

# Resource Group name that will contain the enterprise policy
variable "resource_group_name" {
  description = "Name of the Azure Resource Group for the enterprise policy"
  type        = string
}

# Environment tag for resource identification and cost tracking
variable "environment" {
  description = "Deployment environment (e.g., dev, staging, prod) used for tagging and resource naming"
  type        = string
}

# Azure region where the enterprise policy will be created
variable "location" {
  description = "Azure region for resource deployment. Default is Canada region"
  type        = string
  default     = "Canada"
}

# Name of the Power Platform enterprise policy resource
variable "enterprise_policy_name" {
  description = "Name of the Power Platform enterprise policy resource"
  type        = string
}

# List of virtual networks to be injected into Power Platform
variable "virtual_networks" {
  description = "List of virtual network configurations for network injection. Each VNET must specify the resource ID and subnet name."
  type = list(object({
    id = string # Full Azure Resource ID of the virtual network
    subnet = object({
      name = string # Name of the subnet within the virtual network
    })
  }))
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