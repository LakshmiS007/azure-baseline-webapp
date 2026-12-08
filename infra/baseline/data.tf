# Who is running Terraform (gives tenant_id and your user object_id)
data "azurerm_client_config" "current" {}

# Random 5-char suffix so globally-unique names don't collide (SQL, Key Vault, Storage)
resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
}
