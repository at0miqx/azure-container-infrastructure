output "id" {
  description = "Resource ID of the resource group."
  value       = var.deploy_resource_group ? azurerm_resource_group.main[0].id : data.azurerm_resource_group.this[0].id
}

output "name" {
  description = "Name of the resource group."
  value       = var.deploy_resource_group ? azurerm_resource_group.main[0].name : data.azurerm_resource_group.this[0].name
}

output "location" {
  description = "Azure region of the resource group."
  value       = var.deploy_resource_group ? azurerm_resource_group.main[0].location : data.azurerm_resource_group.this[0].location
}
