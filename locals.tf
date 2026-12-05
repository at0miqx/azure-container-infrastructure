locals {
  suffix = "${var.name}-${var.environment}-${var.location}-${var.platform_version}"

  tags = {
    project_name = var.name
    environment  = var.environment
  }
}