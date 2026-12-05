output "vm_id" {
  description = "Identyfikator maszyny wirtualnej"
  value       = azurerm_linux_virtual_machine.vm.id
}

output "vm_public_ip" {
  description = "Publiczny adres IPv4 maszyny"
  value       = azurerm_public_ip.vm.ip_address
}

output "vm_private_ip" {
  description = "Prywatny adres IPv4 maszyny"
  value       = azurerm_network_interface.vm.private_ip_address
}

output "data_disk_id" {
  description = "Identyfikator dysku danych (pusta lista, jeśli dysk jest wyłączony)"
  value       = [for disk in azurerm_managed_disk.data_disk : disk.id]
}
