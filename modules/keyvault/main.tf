data "azurerm_client_config" "current" {}

# === Key Vault ================================================================

resource "azurerm_key_vault" "main" {
  name                       = trimsuffix(substr("kv-${var.suffix}", 0, 24), "-")
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = true
  rbac_authorization_enabled = true

  tags = var.tags
}

# === RBAC: Terraform SP (to write secrets during apply) =======================

resource "azurerm_role_assignment" "terraform_sp" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

# === RBAC: server Container App managed identity ==============================

resource "azurerm_role_assignment" "server_app" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = var.server_principal_id
}

# === RBAC: client Container App managed identity ==============================

resource "azurerm_role_assignment" "client_app" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = var.client_principal_id
}

# === Secrets ==================================================================

resource "azurerm_key_vault_secret" "db_password" {
  name         = "db-password"
  value        = var.db_admin_password
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [azurerm_role_assignment.terraform_sp]
}

resource "azurerm_key_vault_secret" "db_connection_string" {
  name         = "db-connection-string"
  value        = "mysql://${var.db_admin_username}:${var.db_admin_password}@${var.mysql_fqdn}:3306/${var.db_name}"
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [azurerm_role_assignment.terraform_sp]
}

# === Application secrets ======================================================

resource "azurerm_key_vault_secret" "jwt_secret" {
  count        = var.jwt_secret != "" ? 1 : 0
  name         = "jwt-secret"
  value        = var.jwt_secret
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [azurerm_role_assignment.terraform_sp]
}

resource "azurerm_key_vault_secret" "groq_api_key" {
  count        = var.groq_api_key != "" ? 1 : 0
  name         = "groq-api-key"
  value        = var.groq_api_key
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [azurerm_role_assignment.terraform_sp]
}

resource "azurerm_key_vault_secret" "smtp_password" {
  count        = var.smtp_password != "" ? 1 : 0
  name         = "smtp-password"
  value        = var.smtp_password
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [azurerm_role_assignment.terraform_sp]
}

resource "azurerm_key_vault_secret" "admin_password" {
  count        = var.admin_password != "" ? 1 : 0
  name         = "admin-password"
  value        = var.admin_password
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [azurerm_role_assignment.terraform_sp]
}
