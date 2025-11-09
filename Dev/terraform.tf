terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.2.0"
    }
    azapi = {
      source  = "Azure/azapi"
      version = "~>2.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "contoso-prd-infra-st-rg"
    storage_account_name = "contosoprdtfstate"
    container_name       = "powerapps"
    key                  = "Dev/terraform.tfstate"
    access_key           = "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
  }
}
