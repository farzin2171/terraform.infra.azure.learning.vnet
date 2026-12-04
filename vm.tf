# Test VMs: one per VNet, private IPs only. Ping peer2-vm from peer1-vm to verify the peering.
# NOTE: the hard-coded password is for this learning sample only.
resource "azurerm_network_interface" "main1" {
  name                = "peer1-nic"
  location            = azurerm_resource_group.vnetResourceGroup.location
  resource_group_name = azurerm_resource_group.vnetResourceGroup.name

  ip_configuration {
    name                          = "testconfiguration1"
    subnet_id                     = azurerm_subnet.subnet1.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_virtual_machine" "main1" {
  name                  = "peer1-vm"
  location              = azurerm_resource_group.vnetResourceGroup.location
  resource_group_name   = azurerm_resource_group.vnetResourceGroup.name
  network_interface_ids = [azurerm_network_interface.main1.id]
  vm_size               = "Standard_D2s_v7"

  
   delete_os_disk_on_termination = true
  

  storage_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
  storage_os_disk {
    name              = "myosdisk2"
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Standard_LRS"
  }
  os_profile {
    computer_name  = "hostname"
    admin_username = "testadmin"
    admin_password = "Password1234!"
  }
  os_profile_linux_config {
    disable_password_authentication = false
  }
  tags = {
    environment = "staging"
  }
}


resource "azurerm_network_interface" "main2" {
  name                = "peer2-nic"
  location            = azurerm_resource_group.vnetResourceGroup.location
  resource_group_name = azurerm_resource_group.vnetResourceGroup.name

  ip_configuration {
    name                          = "testconfiguration1"
    subnet_id                     = azurerm_subnet.subnet2.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_virtual_machine" "main2" {
  name                  = "peer2-vm"
  location              = azurerm_resource_group.vnetResourceGroup.location
  resource_group_name   = azurerm_resource_group.vnetResourceGroup.name
  network_interface_ids = [azurerm_network_interface.main2.id]
  vm_size               = "Standard_D2s_v7"

  # Uncomment this line to delete the OS disk automatically when deleting the VM
   delete_os_disk_on_termination = true

  

  storage_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
  storage_os_disk {
    name              = "myosdisk1"
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Standard_LRS"
  }
  os_profile {
    computer_name  = "hostname"
    admin_username = "testadmin"
    admin_password = "Password1234!"
  }
  os_profile_linux_config {
    disable_password_authentication = false
  }
  tags = {
    environment = "dev"
  }
}