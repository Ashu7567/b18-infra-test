terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16.0"
    }
  }
  # backend "azurerm" {
  #   resource_group_name  = "rg-devopsinsiders"
  #   storage_account_name = "stpreprod7567"
  #   container_name       = "tfstate"
  #   key                  = "preprod.terraform.tfstate"
  # }

}

provider "azurerm" {
  features {}
}
