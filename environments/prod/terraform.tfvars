name                  = "aci-demo"
prefix                = "acidemo"
environment           = "prod"
location              = "southindia"
platform_version      = "v1"
deploy_resource_group = true
resource_group_name   = "rg-aci-demo-prod-southindia-01"

vnet_address_space = "10.0.0.0/16"
aca_subnet_prefix  = "10.0.0.0/23"
pep_subnet_prefix  = "10.0.2.0/24"

acr_sku = "Basic"

server_image  = ""
client_image  = ""
server_cpu    = 0.5
server_memory = "1Gi"
client_cpu    = 0.5
client_memory = "1Gi"

db_name           = "aci-demo-db"
db_admin_username = "mysqladmin"
mysql_sku_name    = "B_Standard_B1ms"
mysql_version     = "8.0.21"
mysql_storage_gb  = 20

smtp_host            = "smtp.gmail.com"
smtp_port            = "587"
smtp_user            = ""
smtp_from            = "ACI Resource Management"
admin_username       = "admin@gmail.com"
next_public_app_name = "Resource Manager Engine"
