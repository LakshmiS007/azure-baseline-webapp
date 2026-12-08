# Private DNS zones used by private endpoints (one per service type)
locals {
  private_dns_zones = {
    sql   = "privatelink.database.windows.net"  # Azure SQL
    vault = "privatelink.vaultcore.azure.net"   # Key Vault
    blob  = "privatelink.blob.core.windows.net" # Storage (blob)
    web   = "privatelink.azurewebsites.net"     # App Service (Day 5)
  }
}

resource "azurerm_private_dns_zone" "this" {
  for_each            = local.private_dns_zones
  name                = each.value
  resource_group_name = azurerm_resource_group.main.name
  tags                = var.tags
}

# Link each zone to the VNet so resources inside the VNet use it for name resolution
resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  for_each              = local.private_dns_zones
  name                  = "link-${each.key}-${local.name_suffix}"
  resource_group_name   = azurerm_resource_group.main.name
  private_dns_zone_name = azurerm_private_dns_zone.this[each.key].name
  virtual_network_id    = azurerm_virtual_network.main.id
  registration_enabled  = false # PE records are added by DNS zone groups, not auto-registration
  tags                  = var.tags
}
