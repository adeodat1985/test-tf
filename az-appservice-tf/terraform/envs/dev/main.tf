locals {
  env = var.environment
  name_prefix = "${var.project}-${local.env}"
}

resource "azurerm_resource_group" "rg" {
  name     = "${local.name_prefix}-rg"
  location = var.location
}

module "appservice" {
  source = "../../modules/appservice"

  project_name   = var.project
  environment    = var.environment
  location       = var.location
  resource_group = azurerm_resource_group.rg.name

  app_service_plan_sku = var.app_service_plan_sku
}


module "networking" {
  source        = "../../modules/networking"
  project_name  = var.project
  environment   = var.environment
  location      = var.location
  resource_group = azurerm_resource_group.rg.name
}

resource "azurerm_app_service_virtual_network_swift_connection" "webapp_vnet" {
  app_service_id = module.appservice.webapp_id
  subnet_id      = module.networking.subnet_app_id
}