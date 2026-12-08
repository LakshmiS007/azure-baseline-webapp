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
