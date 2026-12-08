output "resource_group_name" {
  description = "Resource group holding the Terraform state"
  value       = azurerm_resource_group.tfstate.name
}

output "storage_account_name" {
  description = "Storage account holding the Terraform state"
  value       = azurerm_storage_account.tfstate.name
}

output "container_name" {
  description = "Blob container for .tfstate files"
  value       = azurerm_storage_container.tfstate.name
}
