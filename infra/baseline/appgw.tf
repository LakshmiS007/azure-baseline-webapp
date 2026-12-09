resource "azurerm_public_ip" "appgw" {
  count               = var.enable_appgw ? 1 : 0
  name                = "pip-appgw-${local.name_suffix}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"] # zone-redundant IP
  tags                = var.tags
}

# ---------- WAF policy: the "metal detector" rulebook ----------
resource "azurerm_web_application_firewall_policy" "main" {
  count               = var.enable_appgw ? 1 : 0
  name                = "wafp-${local.name_suffix}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  policy_settings {
    enabled                     = true
    mode                        = "Prevention" # block attacks (Detection = only log)
    request_body_check          = true
    max_request_body_size_in_kb = 128
    file_upload_limit_in_mb     = 100
  }

  managed_rules {
    managed_rule_set {
      type    = "Microsoft_DefaultRuleSet" # OWASP-based: SQLi, XSS, etc.
      version = "2.1"
    }
    managed_rule_set {
      type    = "Microsoft_BotManagerRuleSet" # known bad bots
      version = "1.0"
    }
  }

  tags = var.tags
}

# ---------- Application Gateway: the "receptionist" ----------
locals {
  appgw_names = {
    gw_ip_config  = "gw-ip-config"
    frontend_ip   = "fe-public-ip"
    frontend_port = "fe-port-80"
    listener      = "listener-http"
    backend_pool  = "be-pool-app"
    backend_http  = "be-https-app"
    probe         = "probe-app"
    rule          = "rule-http-to-app"
  }
}

resource "azurerm_application_gateway" "main" {
  count               = var.enable_appgw ? 1 : 0
  name                = "agw-${local.name_suffix}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  zones               = ["1", "2", "3"] # instances spread across 3 datacenters
  firewall_policy_id  = azurerm_web_application_firewall_policy.main[0].id
  tags                = var.tags

  sku {
    name = "WAF_v2"
    tier = "WAF_v2"
  }

  autoscale_configuration {
    min_capacity = 0 # lab: scale to minimum when idle
    max_capacity = 2
  }

  # Modern TLS policy (old default policies are deprecated)
  ssl_policy {
    policy_type = "Predefined"
    policy_name = "AppGwSslPolicy20220101"
  }

  # Which subnet the gateway instances live in
  gateway_ip_configuration {
    name      = local.appgw_names.gw_ip_config
    subnet_id = azurerm_subnet.appgw.id
  }

  # Front side: public IP + port customers hit
  frontend_ip_configuration {
    name                 = local.appgw_names.frontend_ip
    public_ip_address_id = azurerm_public_ip.appgw[0].id
  }

  frontend_port {
    name = local.appgw_names.frontend_port
    port = 80 # lab: HTTP only (prod: 443 + cert from Key Vault)
  }

  http_listener {
    name                           = local.appgw_names.listener
    frontend_ip_configuration_name = local.appgw_names.frontend_ip
    frontend_port_name             = local.appgw_names.frontend_port
    protocol                       = "Http"
  }

  # Back side: the app's hostname -> private DNS -> PE 10.10.3.7
  backend_address_pool {
    name  = local.appgw_names.backend_pool
    fqdns = [azurerm_linux_web_app.main.default_hostname]
  }

  backend_http_settings {
    name                                = local.appgw_names.backend_http
    protocol                            = "Https"
    port                                = 443
    cookie_based_affinity               = "Disabled"
    request_timeout                     = 30
    pick_host_name_from_backend_address = true # send Host: app-...azurewebsites.net
    probe_name                          = local.appgw_names.probe
  }

  # Health check: "is the banker alive?"
  probe {
    name                                      = local.appgw_names.probe
    protocol                                  = "Https"
    path                                      = "/" # Day 9: switch to /health with our image
    interval                                  = 30
    timeout                                   = 30
    unhealthy_threshold                       = 3
    pick_host_name_from_backend_http_settings = true

    match {
      status_code = ["200-399"]
    }
  }

  # Glue: listener -> backend pool using these settings
  request_routing_rule {
    name                       = local.appgw_names.rule
    priority                   = 100
    rule_type                  = "Basic"
    http_listener_name         = local.appgw_names.listener
    backend_address_pool_name  = local.appgw_names.backend_pool
    backend_http_settings_name = local.appgw_names.backend_http
  }
}
