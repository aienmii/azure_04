resource "azurerm_managed_disk" "data_disk" {
  count = var.data_disk_size_gb > 0 ? 1 : 0

  name                 = local.data_disk_name
  resource_group_name  = data.azurerm_resource_group.vm.name
  location             = data.azurerm_resource_group.vm.location
  storage_account_type = "Standard_LRS"
  create_option        = "Empty"
  disk_size_gb         = var.data_disk_size_gb
  zone                 = var.vm_availability_zone

  tags = local.project_tags
}

resource "azurerm_virtual_machine_data_disk_attachment" "data_disk" {
  count = var.data_disk_size_gb > 0 ? 1 : 0

  managed_disk_id    = azurerm_managed_disk.data_disk[count.index].id
  virtual_machine_id = azurerm_linux_virtual_machine.vm.id
  lun                = 0
  caching            = "ReadWrite"
}
