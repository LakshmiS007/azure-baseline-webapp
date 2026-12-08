resource "azurerm_service_plan" "main" {
  name                   = "asp-${local.name_suffix}"
  resource_group_name    = azurerm_resource_group.main.name
  location               = azurerm_resource_group.main.location
  os_type                = "Linux"
  sku_name               = var.app_service_sku
  worker_count           = 1     # lab: 1 instance
  zone_balancing_enabled = false # production: true + 3 instances (one per zone)
  tags                   = var.tags
}

resource "azurerm_linux_web_app" "main" {
  name                                           = "app-${local.name_suffix}-${random_string.suffix.result}"
  resource_group_name                            = azurerm_resource_group.main.name
  location                                       = azurerm_resource_group.main.location
  service_plan_id                                = azurerm_service_plan.main.id
  https_only                                     = true
  public_network_access_enabled                  = false # inbound only via private endpoint
  virtual_network_subnet_id                      = azurerm_subnet.app_integration.id
  ftp_publish_basic_authentication_enabled       = false # no FTP/basic-auth deploy credentials
  webdeploy_publish_basic_authentication_enabled = false

  identity {
    type = "SystemAssigned" # Managed Identity: Azure-managed credentials for the app
  }

  site_config {
    always_on              = true
    minimum_tls_version    = "1.2"
    ftps_state             = "Disabled"
    vnet_route_all_enabled = true # ALL outbound traffic goes through the VNet

    application_stack {
      # Placeholder image until the CD pipeline deploys ours from ACR (Day 9)
      docker_image_name   = "appsvc/staticsite:latest"
      docker_registry_url = "https://mcr.microsoft.com"
    }
  }

  app_settings = {
    KEY_VAULT_URI        = azurerm_key_vault.main.vault_uri
    STORAGE_ACCOUNT_NAME = azurerm_storage_account.app.name
    SQL_SERVER_FQDN      = azurerm_mssql_server.main.fully_qualified_domain_name
    SQL_DATABASE_NAME    = azurerm_mssql_database.app.name
  }

  # The pipeline owns the running image; Terraform must not revert it
  lifecycle {
    ignore_changes = [
      site_config[0].application_stack[0].docker_image_name,
      site_config[0].application_stack[0].docker_registry_url,
    ]
  }

  tags = var.tags
}

# ---------- Managed Identity permissions (no secrets needed) ----------
resource "azurerm_role_assignment" "app_kv_secrets_user" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets User" # read secrets only
  principal_id         = azurerm_linux_web_app.main.identity[0].principal_id
}

resource "azurerm_role_assignment" "app_blob_contributor" {
  scope                = azurerm_storage_account.app.id
  role_definition_name = "Storage Blob Data Contributor" # read/write blobs
  principal_id         = azurerm_linux_web_app.main.identity[0].principal_id
}
