variable "project" {
  description = "Nazwa projektu = nazwa repo; używana m.in. w kluczu stanu (backend.tf)"
  type        = string
  default     = "lab007c-vmss"
}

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

variable "os_disk_storage_type" {
  description = "Typ magazynu dysku systemu operacyjnego"
  type        = string
  default     = "Premium_LRS"
}

variable "allowed_ssh_cidr" {
  description = "Adres lub zakres CIDR, z którego dozwolony jest SSH do jump hosta (np. 203.0.113.10/32)"
  type        = string
  default     = "57.128.236.223/32"

  validation {
    condition     = can(cidrhost(var.allowed_ssh_cidr, 0)) && var.allowed_ssh_cidr != "0.0.0.0/0"
    error_message = "Podaj konkretny adres w notacji CIDR, np. 203.0.113.10/32 (nie 0.0.0.0/0)."
  }
}

variable "image_source" {
  description = "Źródło obrazu VMSS: own (własny w galerii), shared (współdzielony w galerii) lub platform (platformowy)"
  type        = string
  default     = "/subscriptions/56e817a0-7857-4bf5-8a57-9b5e8c047409/resourceGroups/rg-common-26/providers/Microsoft.Compute/galleries/gal_labs_26/images/img-lab007-base/versions/1.0.0"

  validation {
    condition     = contains(["own", "shared", "platform"], var.image_source)
    error_message = "image_source musi mieć wartość own, shared lub platform."
  }
}

variable "shared_image_id" {
  description = "Pełne ID wersji obrazu prowadzącego (/SharedGalleries/<id>/Images/<obraz>/Versions/<wersja>); wymagane dla image_source = shared"
  type        = string
  default     = null

  validation {
    condition     = var.image_source != "shared" || var.shared_image_id != null
    error_message = "Dla image_source = shared podaj shared_image_id."
  }
}
