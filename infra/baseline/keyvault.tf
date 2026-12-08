resource "azurerm_key_vault" "main" {
  name                          = "kv-${local.name_suffix}-${random_string.suffix.result}"
  location                      = azurerm_resource_group.main.location
  resource_group_name           = azurerm_resource_group.main.name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = "standard"
  rbac_authorization_enabled    = true  # Azure RBAC instead of access policies
  soft_delete_retention_days    = 7     # minimum; deleted vault recoverable for 7 days
  purge_protection_enabled      = false # lab only: true in production
  public_network_access_enabled = false # reachable only via private endpoint

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }

  tags = var.tags
}
