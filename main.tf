data "azurerm_client_config" "current" {}

# === Resource Group ===========================================================

module "resoure_group" {
  source = "./modules/resource_group"

  location = var.location

  deploy_resource_group = var.deploy_resource_group
  resource_group_name   = var.resource_group_name

  tags = local.tags
}

# === Networking ===============================================================

module "networking" {
  source = "./modules/networking"

  suffix              = local.suffix
  environment         = var.environment
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  vnet_address_space = var.vnet_address_space
  aca_subnet_prefix  = var.aca_subnet_prefix
  pep_subnet_prefix  = var.pep_subnet_prefix
  mysql_server_id    = module.mysql.server_id

  tags = local.tags
}

# === ACR ======================================================================

module "acr" {
  source = "./modules/acr"

  suffix              = local.suffix
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  acr_sku             = var.acr_sku

  tags = local.tags
}

# === MySQL ====================================================================

module "mysql" {
  source = "./modules/mysql"

  suffix              = local.suffix
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  db_admin_username = var.db_admin_username
  db_name           = var.db_name
  sku_name          = var.mysql_sku_name
  mysql_version     = var.mysql_version
  storage_gb        = var.mysql_storage_gb

  tags = local.tags
}

# === Container Apps ===========================================================

module "container_apps" {
  source = "./modules/container_apps"

  suffix              = local.suffix
  environment         = var.environment
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  aca_subnet_id       = module.networking.aca_subnet_id
  acr_id              = module.acr.acr_id

  acr_login_server = module.acr.login_server

  server_image  = var.server_image
  client_image  = var.client_image
  server_cpu    = var.server_cpu
  server_memory = var.server_memory
  client_cpu    = var.client_cpu
  client_memory = var.client_memory

  mysql_fqdn        = module.mysql.server_fqdn
  db_name           = var.db_name
  db_admin_username = var.db_admin_username
  db_admin_password = module.mysql.db_password

  # Application secrets
  jwt_secret     = var.jwt_secret
  groq_api_key   = var.groq_api_key
  smtp_password  = var.smtp_password
  admin_password = var.admin_password

  # SMTP + admin config
  smtp_host      = var.smtp_host
  smtp_port      = var.smtp_port
  smtp_user      = var.smtp_user
  smtp_from      = var.smtp_from
  admin_username = var.admin_username

  tags = local.tags

  depends_on = [module.mysql, module.acr]
}

# === Key Vault ================================================================

module "keyvault" {
  source = "./modules/keyvault"

  suffix              = local.suffix
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  server_principal_id = module.container_apps.server_principal_id
  client_principal_id = module.container_apps.client_principal_id

  db_admin_username = var.db_admin_username
  db_admin_password = var.db_admin_password
  db_name           = var.db_name
  mysql_fqdn        = module.mysql.server_fqdn


  # Application secrets
  jwt_secret     = var.jwt_secret
  groq_api_key   = var.groq_api_key
  smtp_password  = var.smtp_password
  admin_password = var.admin_password

  tags = local.tags

  depends_on = [module.container_apps, module.mysql, module.acr]
}
