resource "azurerm_resource_group" "rg" {
  name     = "finserve-${var.env}-rg"
  location = "westeurope"
}

resource "azurerm_virtual_network" "vnet" {
  name                = "finserve-${var.env}-vnet"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.20.0.0/16"]
}

resource "azurerm_subnet" "snet" {
  name                 = "snet-main"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.20.1.0/24"]
}
