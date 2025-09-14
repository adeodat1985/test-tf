variable "resource_group" { type = string }
variable "location" { type = string }
variable "project_name" { type = string }
variable "environment" { type = string }

locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

resource "azurerm_virtual_network" "vnet" {
  name                = "${local.name_prefix}-vnet"
  address_space       = ["10.10.0.0/16"]
  location            = var.location
  resource_group_name = var.resource_group
}

resource "azurerm_subnet" "subnet_app" {
  name                 = "subnet-app"
  resource_group_name  = var.resource_group
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.10.1.0/24"]
}

resource "azurerm_subnet" "subnet_infra" {
  name                 = "subnet-infra"
  resource_group_name  = var.resource_group
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.10.2.0/24"]
}

output "vnet_id" {
  value = azurerm_virtual_network.vnet.id
}

output "subnet_app_id" {
  value = azurerm_subnet.subnet_app.id
}

output "subnet_infra_id" {
  value = azurerm_subnet.subnet_infra.id
}
