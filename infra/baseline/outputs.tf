output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

output "vnet_id" {
  value = azurerm_virtual_network.main.id
}

output "subnet_ids" {
  value = {
    appgw             = azurerm_subnet.appgw.id
    app_integration   = azurerm_subnet.app_integration.id
    private_endpoints = azurerm_subnet.private_endpoints.id
  }
}

output "private_dns_zone_ids" {
  value = { for k, z in azurerm_private_dns_zone.this : k => z.id }
}

output "sql_server_fqdn" {
  value = azurerm_mssql_server.main.fully_qualified_domain_name
}

output "key_vault_name" {
  value = azurerm_key_vault.main.name
}

output "app_storage_account_name" {
  value = azurerm_storage_account.app.name
}

output "private_endpoint_ips" {
  value = { for k, pe in azurerm_private_endpoint.this : k => pe.private_service_connection[0].private_ip_address }
}
output "web_app_name" {
  value = azurerm_linux_web_app.main.name
}

output "web_app_default_hostname" {
  value = azurerm_linux_web_app.main.default_hostname
}

output "web_app_principal_id" {
  value = azurerm_linux_web_app.main.identity[0].principal_id
}

output "appgw_public_ip" {
  description = "Public IP of App Gateway (null when enable_appgw = false)"
  value       = one(azurerm_public_ip.appgw[*].ip_address)
}
