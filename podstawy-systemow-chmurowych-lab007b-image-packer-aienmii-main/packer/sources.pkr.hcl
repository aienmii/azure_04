# Konfiguracja dla Azure ARM Builder
source "azure-arm" "debian" {
  # Authentication
  use_azure_cli_auth = true

  # Azure Infrastructure
  subscription_id = var.subscription_id
  location        = var.location

  # Nazwnictwo obrazów
  capture_name_prefix               = var.vm_prefix
  managed_image_name                = var.image_name # img-lab007-base
  managed_image_resource_group_name = var.resource_group_name

  # Tymaczasowe zasoby packera - nazwy
  temp_resource_group_name = "rg-${var.vm_prefix}-packer-temp"
  temp_compute_name        = "vm-${var.vm_prefix}-packer-temp"
  temp_nic_name            = "nic-${var.vm_prefix}-packer-temp"
  temp_os_disk_name        = "osdisk-${var.vm_prefix}-packer-temp"

  # Storage and Gallery Settings
  managed_image_zone_resilient       = true
  managed_image_storage_account_type = "Standard_LRS"
  disk_additional_size               = var.disk_additional_size

  # Shared Image Gallery Destination
  shared_image_gallery_destination {
    subscription   = var.subscription_id
    resource_group = var.gallery_resource_group_name
    gallery_name   = var.gallery_name
    image_name     = var.image_name
    image_version  = var.image_version
  }

  # Base Image Parameters
  os_type         = var.base_image_params.os_type
  image_publisher = var.base_image_params.image_publisher
  image_offer     = var.base_image_params.image_offer
  image_sku       = var.base_image_params.image_sku
  image_version   = var.base_image_params.image_version

  # VM Configuration
  vm_size         = var.vm_size
  os_disk_size_gb = var.os_disk_size_gb
  # Polling and Timeout
  polling_duration_timeout = "15m"

  # Azure Tags
  azure_tags = {
    course  = "pk-cloud-basics"
    year    = "2026"
    lab     = "007a"
    student = var.student_id
    project = "lab007b-image-packer"
  }
}
