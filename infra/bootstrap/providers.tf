terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
  # No backend block: this bootstrap keeps LOCAL state on purpose.
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}
