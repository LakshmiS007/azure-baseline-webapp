# One private endpoint per service; keys match the DNS zone keys in dns.tf
locals {
  private_endpoints = {
    sql   = { resource_id = azurerm_mssql_server.main.id, subresource = "sqlServer" }
    vault = { resource_id = azurerm_key_vault.main.id, subresource = "vault" }
    blob  = { resource_id = azurerm_storage_account.app.id, subresource = "blob" }
    web   = { resource_id = azurerm_linux_web_app.main.id, subresource = "sites" }
  }
}

resource "azurerm_private_endpoint" "this" {
  for_each                      = local.private_endpoints
  name                          = "pe-${each.key}-${local.name_suffix}"
  location                      = azurerm_resource_group.main.location
  resource_group_name           = azurerm_resource_group.main.name
  subnet_id                     = azurerm_subnet.private_endpoints.id
  custom_network_interface_name = "nic-pe-${each.key}-${local.name_suffix}"

  private_service_connection {
    name                           = "psc-${each.key}"
    private_connection_resource_id = each.value.resource_id
    subresource_names              = [each.value.subresource]
    is_manual_connection           = false
  }

  # Auto-creates the A record (name -> private IP) in the matching privatelink zone
  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [azurerm_private_dns_zone.this[each.key].id]
  }

  tags = var.tags
}
