data "azurerm_resource_group" "rg" {
  name = "finserve-${var.env}-rg"
}

data "azurerm_client_config" "current" {}

