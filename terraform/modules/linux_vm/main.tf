resource "azurerm_network_interface" "vm" {
  name                = "${var.prefix}-${var.environment}-vm-nic"
  location            = var.location
  resource_group_name = var.resource_group_name
  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = var.subnet_vm_id
    private_ip_address_allocation = "Dynamic"
  }
  tags = var.tags
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                  = "${var.prefix}-${var.environment}-vm"
  resource_group_name   = var.resource_group_name
  location              = var.location
  size                  = var.vm_size
  admin_username        = var.admin_username
  network_interface_ids = [azurerm_network_interface.vm.id]
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }
  disable_password_authentication = true
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
  identity { type = "SystemAssigned" }
  tags = var.tags
}

output "vm_name" {
  value = azurerm_linux_virtual_machine.vm.name
}
output "nic_id" {
  value = azurerm_network_interface.vm.id
}
