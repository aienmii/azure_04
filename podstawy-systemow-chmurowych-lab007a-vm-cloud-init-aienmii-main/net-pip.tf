resource "azurerm_public_ip" "vm" {
  name                = local.pip_name
  resource_group_name = data.azurerm_resource_group.vm.name
  location            = data.azurerm_resource_group.vm.location
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = local.project_tags
}
