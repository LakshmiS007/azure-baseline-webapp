resource "azurerm_storage_account" "app" {
  name                            = "st${var.workload}${var.environment}${random_string.suffix.result}"
  resource_group_name             = azurerm_resource_group.main.name
  location                        = azurerm_resource_group.main.location
  account_kind                    = "StorageV2"
  account_tier                    = "Standard"
  account_replication_type        = "LRS" # lab; ZRS in production
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false # identity (Entra ID) access only
  default_to_oauth_authentication = true
  public_network_access_enabled   = false # reachable only via private endpoint
  tags                            = var.tags
}

# Created via the management plane (ARM), so it works even with public access off
resource "azurerm_storage_container" "app_data" {
  name                  = "app-data"
  storage_account_id    = azurerm_storage_account.app.id
  container_access_type = "private"
}
