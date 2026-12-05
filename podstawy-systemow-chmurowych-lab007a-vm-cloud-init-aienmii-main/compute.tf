resource "azurerm_linux_virtual_machine" "vm" {
  name                = local.vm_name
  resource_group_name = data.azurerm_resource_group.vm.name
  location            = data.azurerm_resource_group.vm.location
  size                = var.vm_size
  zone                = var.vm_availability_zone
  admin_username      = var.vm_admin_username

  priority        = var.use_spot ? "Spot" : "Regular"
  eviction_policy = var.use_spot ? "Deallocate" : null
  max_bid_price   = var.use_spot ? -1 : null

  network_interface_ids = [azurerm_network_interface.vm.id]

  disable_password_authentication = true

  admin_ssh_key {
    username   = var.vm_admin_username
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  os_disk {
    name                 = "osdisk-${local.wl}-${local.yy}"
    caching              = "ReadWrite"
    storage_account_type = var.os_disk_storage_type
    disk_size_gb         = var.os_disk_size_gb
  }

  source_image_id = var.use_custom_image ? data.azurerm_shared_image_version.custom_image[0].id : null

  dynamic "source_image_reference" {
    for_each = var.use_custom_image ? [] : [true]
    content {
      publisher = "Debian"
      offer     = "debian-13"
      sku       = "13-gen2"
      version   = "latest"
    }
  }

  custom_data = filebase64(var.use_custom_image ? "${path.module}/cloud-init-dd.yaml" : "${path.module}/cloud-init.yaml")

  tags = local.project_tags
}
