terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate-baseline"
    storage_account_name = "sttfstatebaseline12245"
    container_name       = "tfstate"
    key                  = "baseline-dev.tfstate" # blob name of this stack's state
  }
}
