data "azurerm_resource_group" "common" {
  name = local.rg.common
}

data "azurerm_resource_group" "vm" {
  name = local.rg.vm
}

data "azurerm_virtual_network" "common" {
  name                = local.common.vnet
  resource_group_name = data.azurerm_resource_group.common.name
}

data "azurerm_subnet" "labs_a" {
  name                 = "snet-labs-a"
  virtual_network_name = data.azurerm_virtual_network.common.name
  resource_group_name  = data.azurerm_resource_group.common.name
}

data "azurerm_shared_image_version" "custom_image" {
  count = var.use_custom_image ? 1 : 0

  image_name          = local.common.image_base
  name                = "latest"
  gallery_name        = local.common.gallery
  resource_group_name = data.azurerm_resource_group.common.name
}
