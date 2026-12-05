variable "location" {
  description = "Azure region to deploy"
  type        = string
}

variable "deploy_resource_group" {
  description = "Flag to implement/skip deployment of resource group"
  type        = bool
}

variable "resource_group_name" {
  description = "Resource Group to deploy resources to"
  type        = string
}

variable "tags" {
  description = "default tags"
  type        = map(string)
}