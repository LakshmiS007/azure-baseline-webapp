terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "azurerm" {
  subscription_id = var.subscription_id

  features {
    key_vault {
      purge_soft_delete_on_destroy    = true # lab: fully delete vault on destroy so the name can be reused
      recover_soft_deleted_key_vaults = true
    }
    storage {
      data_plane_available = false # don't call blob/queue endpoints (they're private now)
    }
  }
}
