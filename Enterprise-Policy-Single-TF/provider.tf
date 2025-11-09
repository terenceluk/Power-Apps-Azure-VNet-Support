
provider "azurerm" {
  # contoso Infrastructure - Dev - INTEGRATION 
  #alias = "contoso-Infrastructure-Dev-Integration"
  subscription_id = "xxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
  features {}
  #use_oidc = true
}

provider "azurerm" {
  # contoso Infrastructure - Prod 
  # alias = "contoso-Infrastructure-Hub-Prod"
  alias = "cross_sub"
  subscription_id = "xxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
  features {}
  #use_oidc = true
}