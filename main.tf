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
resource "azurerm_resource_group" "bad_fmt" {
name="rg-bad"
location="uaenorth"
}
