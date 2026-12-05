variable "suffix" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "acr_sku" {
  description = "SKU for the Azure Container Registry (Basic, Standard, or Premium)."
  type        = string
}

variable "acr_sku" {
  description = "SKU for the Azure Container Registry (Basic, Standard, or Premium)."
  type        = string
  default     = "Basic"
}

variable "tags" {
  type    = map(string)
  default = {}
}
