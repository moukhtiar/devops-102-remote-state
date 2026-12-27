terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-tofu-state-devops102"
    storage_account_name = "sttofudevops1029335"
    container_name       = "tfstate"
    key                  = "devops-102.tfstate"
    use_azuread_auth     = true
  }

}

provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
}

resource "azurerm_resource_group" "demo" {
  name     = "rg-devops102-pr-plan-demo"
  location = "uaenorth"

  tags = {
    environment = "devops-102"
    managed_by  = "opentofu"
    pr_test     = "plan-diff-demo"
  }
}