variable "suffix" {
  description = "Resource name suffix used for the VNet and subnet names."
  type        = string
}

variable "environment" {
  description = "Deployment environment label."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group to deploy into."
  type        = string
}

variable "vnet_address_space" {
  description = "CIDR block for the VNet."
  type        = string
  default     = "10.0.0.0/16"
}

variable "aca_subnet_prefix" {
  description = "CIDR for the Container Apps Environment subnet (min /23)."
  type        = string
  default     = "10.0.0.0/23"
}

variable "pep_subnet_prefix" {
  description = "CIDR for the Private Endpoint subnet."
  type        = string
  default     = "10.0.2.0/24"
}

variable "mysql_server_id" {
  description = "Resource ID of the MySQL Flexible Server to connect via Private Endpoint."
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
