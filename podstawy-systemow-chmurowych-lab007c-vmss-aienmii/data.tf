# Grupa zasobów labów z VM (lab 2)
data "azurerm_resource_group" "rg" {
  name = local.rg.vm
}

# Wspólna sieć wirtualna z lab 2 (vnet-common-26 w rg-common-26)
data "azurerm_virtual_network" "vnet" {
  name                = local.common.vnet
  resource_group_name = local.rg.common
}

data "azurerm_subnet" "subnet" {
  name                 = "snet-labs-a"
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  resource_group_name  = local.rg.common
}

# Własny obraz z lab 7a: najnowsza wersja img-lab007-base ze wspólnej galerii
data "azurerm_shared_image_version" "own" {
  count               = var.image_source == "own" ? 1 : 0
  image_name          = local.common.image_base
  name                = "latest"
  gallery_name        = local.common.gallery
  resource_group_name = local.rg.common
}

# Wspólny Log Analytics workspace (lab 2) -- metryki Load Balancera
data "azurerm_log_analytics_workspace" "common" {
  name                = local.common.log
  resource_group_name = local.rg.common
}
