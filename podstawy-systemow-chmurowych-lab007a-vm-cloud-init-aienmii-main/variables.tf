variable "project" {
  description = "Nazwa projektu = nazwa repo; używana m.in. w kluczu stanu (backend.tf)"
  type        = string
  default     = "lab007a-vm-cloud-init"
}

# Ograniczenia: konta studenckie mają limit vCPU (quota) per rodzina SKU, często 0 poza rodziną B
# (błąd QuotaExceeded); przed zmianą rozmiaru sprawdź: az vm list-usage -l francecentral -o table
variable "vm_size" {
  description = "Rozmiar maszyny wirtualnej (SKU)"
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "vm_admin_username" {
  description = "Nazwa użytkownika administratora VM"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Ścieżka do publicznego klucza SSH (Ed25519)"
  type        = string
  default     = "~/.ssh/id_ed25519_az.pub"
}

variable "os_disk_size_gb" {
  description = "Rozmiar dysku VM w GB"
  type        = number
  default     = 30
}

variable "data_disk_size_gb" {
  description = "Rozmiar opcjonalnego dysku danych w GB; 0 wyłącza dysk"
  type        = number
  default     = 16

  validation {
    condition     = var.data_disk_size_gb >= 0
    error_message = "Rozmiar dysku danych nie może być ujemny."
  }
}

variable "os_disk_storage_type" {
  description = "Typ magazynu dysku systemu operacyjnego"
  type        = string
  default     = "Standard_LRS"
}

variable "vm_availability_zone" {
  description = "Strefa dostępności maszyny wirtualnej (1, 2 lub 3)"
  type        = string
  default     = "2"

  validation {
    condition     = contains(["1", "2", "3"], var.vm_availability_zone)
    error_message = "Strefa dostępności musi mieć wartość 1, 2 lub 3."
  }
}

variable "use_spot" {
  description = "Uruchomić maszynę jako opcjonalną instancję Spot"
  type        = bool
  default     = false
}

variable "use_custom_image" {
  description = "Użyć najnowszego obrazu z galerii zamiast Debian 13 z Marketplace"
  type        = bool
  default     = false
}

variable "entra_login_object_id" {
  description = "Opcjonalny object ID użytkownika lub grupy dla logowania SSH przez Entra ID"
  type        = string
  default     = null
  nullable    = true
}

variable "allowed_ssh_cidr" {
  description = "Adres lub zakres CIDR, z którego dozwolony jest SSH (np. 203.0.113.10/32)"
  type        = string

  validation {
    condition     = can(cidrhost(var.allowed_ssh_cidr, 0)) && var.allowed_ssh_cidr != "0.0.0.0/0"
    error_message = "Podaj konkretny adres w notacji CIDR, np. 203.0.113.10/32 (nie 0.0.0.0/0)."
  }
}
