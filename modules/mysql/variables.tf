variable "suffix" {
  description = "Resource name suffix used for names."
  type        = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "db_admin_username" {
  type = string
}

variable "db_name" {
  type    = string
  default = "jsync"
}

variable "sku_name" {
  description = "MySQL Flexible Server SKU (e.g. 'B_Standard_B2s')."
  type        = string
}

variable "mysql_version" {
  type    = string
}

variable "storage_gb" {
  type    = number
}

variable "tags" {
  type    = map(string)
  default = {}
}
