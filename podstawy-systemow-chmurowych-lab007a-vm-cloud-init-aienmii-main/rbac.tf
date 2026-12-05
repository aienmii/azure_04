resource "azurerm_role_assignment" "entra_login" {
  count = var.entra_login_object_id == null ? 0 : 1

  scope                = azurerm_linux_virtual_machine.vm.id
  role_definition_name = "Virtual Machine Administrator Login"
  principal_id         = var.entra_login_object_id
}

resource "azurerm_virtual_machine_extension" "entra_login" {
  count = var.entra_login_object_id == null ? 0 : 1

  name                       = "AADSSHLoginForLinux"
  virtual_machine_id         = azurerm_linux_virtual_machine.vm.id
  publisher                  = "Microsoft.Azure.ActiveDirectory.LinuxSSH"
  type                       = "AADSSHLoginForLinux"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true

  tags = local.project_tags
}
