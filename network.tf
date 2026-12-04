
# Resource group holding every resource in this sample.
resource "azurerm_resource_group" "vnetResourceGroup" {
  name     = "vnet-resource-group"
  location = "canadacentral"
}

# VNet 1: 10.0.0.0/16. Address spaces of peered VNets must not overlap.
resource "azurerm_virtual_network" "vnet1" {
  name                = "peer1-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.vnetResourceGroup.location
  resource_group_name = azurerm_resource_group.vnetResourceGroup.name
}


# Subnet for peer1-vm.
resource "azurerm_subnet" "subnet1" {
  name                 = "peer1-subnet"
  resource_group_name  = azurerm_resource_group.vnetResourceGroup.name
  virtual_network_name = azurerm_virtual_network.vnet1.name
  address_prefixes     = ["10.0.0.0/24"]
  
}


# VNet 2: 10.1.0.0/16.
resource "azurerm_virtual_network" "vnet2" {
  name                = "peer2-vnet"
  address_space       = ["10.1.0.0/16"]
  location            = azurerm_resource_group.vnetResourceGroup.location
  resource_group_name = azurerm_resource_group.vnetResourceGroup.name
}


# Subnet for peer2-vm.
resource "azurerm_subnet" "subnet2" {
  name                 = "peer2-subnet"
  resource_group_name  = azurerm_resource_group.vnetResourceGroup.name
  virtual_network_name = azurerm_virtual_network.vnet2.name
  address_prefixes     = ["10.1.0.0/24"]
}

# Peering is one-way: create a link in each direction, or status stays "Initiated".
resource "azurerm_virtual_network_peering" "vnet1-to-vnet2" {
  name                      = "vnet1-to-vnet2"
  resource_group_name       = azurerm_resource_group.vnetResourceGroup.name
  virtual_network_name      = azurerm_virtual_network.vnet1.name
  remote_virtual_network_id = azurerm_virtual_network.vnet2.id
}

resource "azurerm_virtual_network_peering" "vnet2-to-vnet1" {
  name                      = "vnet2-to-vnet1"
  resource_group_name       = azurerm_resource_group.vnetResourceGroup.name
  virtual_network_name      = azurerm_virtual_network.vnet2.name
  remote_virtual_network_id = azurerm_virtual_network.vnet1.id
}













