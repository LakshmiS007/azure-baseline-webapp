resource "azurerm_mssql_server" "main" {
  name                          = "sql-${local.name_suffix}-${random_string.suffix.result}"
  resource_group_name           = azurerm_resource_group.main.name
  location                      = azurerm_resource_group.main.location
  version                       = "12.0"
  minimum_tls_version           = "1.2"
  public_network_access_enabled = false # reachable only via private endpoint

  # Entra ID-only auth: no SQL username/password exists at all
  azuread_administrator {
    login_username              = "sql-entra-admin"
    object_id                   = data.azurerm_client_config.current.object_id
    tenant_id                   = data.azurerm_client_config.current.tenant_id
    azuread_authentication_only = true
  }

  tags = var.tags
}

resource "azurerm_mssql_database" "app" {
  name                 = "sqldb-${local.name_suffix}"
  server_id            = azurerm_mssql_server.main.id
  sku_name             = "Basic" # cheapest tier for the lab (~5 USD/month)
  max_size_gb          = 2
  storage_account_type = "Local" # backup redundancy; use Geo/Zone in production
  tags                 = var.tags
}
