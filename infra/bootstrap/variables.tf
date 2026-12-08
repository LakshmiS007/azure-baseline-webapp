variable "subscription_id" {
  description = "Azure subscription ID to deploy into"
  type        = string
}

variable "location" {
  description = "Azure region for the state storage"
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Resource group that holds only the Terraform state"
  type        = string
  default     = "rg-tfstate-baseline"
}

variable "storage_account_name" {
  description = "Globally unique storage account name (3-24 lowercase letters/digits)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Storage account name must be 3-24 characters, lowercase letters and digits only."
  }
}

variable "container_name" {
  description = "Blob container that stores the .tfstate files"
  type        = string
  default     = "tfstate"
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default = {
    project = "azure-baseline"
    purpose = "tfstate"
    owner   = "lakshmi"
  }
}
