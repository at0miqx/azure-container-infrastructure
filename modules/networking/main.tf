# === VNet =====================================================================

resource "azurerm_virtual_network" "main" {
  name                = "vnet-${var.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = [var.vnet_address_space]

  tags = var.tags
}

# === Container Apps subnet ====================================================

resource "azurerm_subnet" "aca" {
  name                 = "snet-aca-${var.suffix}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [var.aca_subnet_prefix]

  delegation {
    name = "aca-delegation"
    service_delegation {
      name = "Microsoft.App/environments"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
      ]
    }
  }
}

# === Private Endpoint subnet =============================================================

resource "azurerm_subnet" "pep" {
  name                 = "snet-pep-${var.suffix}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [var.pep_subnet_prefix]
}

# === Private Endpoint for MySQL Server ========================================

resource "azurerm_private_endpoint" "pe_mysql" {
  name                = "pe-mysql-${var.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = azurerm_subnet.pep.id

  private_service_connection {
    name                           = "psc-mysql-${var.suffix}"
    private_connection_resource_id = var.mysql_server_id
    subresource_names              = ["mysqlServer"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "pdnszg-mysql-${var.suffix}"
    private_dns_zone_ids = [azurerm_private_dns_zone.mysql.id]
  }

  tags = var.tags
}

# === Private DNS zone for MySQL ===============================================

resource "azurerm_private_dns_zone" "mysql" {
  name                = "privatelink.mysql.database.azure.com"
  resource_group_name = var.resource_group_name

  tags = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "mysql" {
  name                  = "pdnsl-mysql-${var.suffix}"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.mysql.name
  virtual_network_id    = azurerm_virtual_network.main.id
  registration_enabled  = false

  tags = var.tags
}
