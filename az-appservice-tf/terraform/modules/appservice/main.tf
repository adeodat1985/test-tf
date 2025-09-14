variable "project_name" { type = string }
variable "environment" { type = string }
variable "resource_group" { type = string }
variable "location" { type = string }
variable "app_service_plan_sku" { type = string default = "P1v2" }

locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

resource "azurerm_app_service_plan" "asp" {
  name                = "${local.name_prefix}-asp"
  location            = var.location
  resource_group_name = var.resource_group
  kind                = "Linux"             
  reserved            = true                
  sku {
    tier = "PremiumV2"
    size = var.app_service_plan_sku
  }
}

resource "azurerm_linux_web_app" "webapp" {
  name                = "${local.name_prefix}-web"
  location            = var.location
  resource_group_name = var.resource_group
  service_plan_id     = azurerm_app_service_plan.asp.id

  identity { type = "SystemAssigned" }

  site_config {
    linux_fx_version = "NODE|18-lts"  
    always_on = true
  }

  app_settings = {
    "WEBSITE_RUN_FROM_PACKAGE" = "1"
    "APPINSIGHTS_INSTRUMENTATIONKEY" = azurerm_application_insights.ai.instrumentation_key
    "KeyVaultName" = azurerm_key_vault.kv.name
  }
}

resource "azurerm_application_insights" "ai" {
  name                = "${local.name_prefix}-ai"
  location            = var.location
  resource_group_name = var.resource_group
  application_type    = "web"
}

resource "azurerm_key_vault" "kv" {
  name                        = "${local.name_prefix}-kv"
  location                    = var.location
  resource_group_name         = var.resource_group
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  sku_name                    = "standard"
  purge_protection_enabled    = false
  soft_delete_enabled         = true
  soft_delete_retention_days  = 30

  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = azurerm_linux_web_app.webapp.identity.principal_id
    secret_permissions = ["get","list"]
  }
}

data "azurerm_client_config" "current" {}

output "webapp_default_hostname" {
  value = azurerm_linux_web_app.webapp.default_site_hostname
}
