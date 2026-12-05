# Azure Infrastructure
variable "subscription_id" {
  type        = string
  description = "Azure Subscription ID"
  default     = env("ARM_SUBSCRIPTION_ID")
}

variable "student_id" {
  type        = string
  description = "Identyfikator studenta (tag student) -- ze zmiennej TF_VAR_student_id"
  default     = env("TF_VAR_student_id")
}

variable "resource_group_name" {
  type        = string
  description = "Grupa zasobów dla obrazu zarządzanego (managed image) -- lab 2"
  default     = "rg-labs-vm-26"
}

variable "gallery_resource_group_name" {
  type        = string
  description = "Grupa zasobów wspólnej galerii obrazów -- lab 2"
  default     = "rg-common-26"
}

variable "location" {
  type        = string
  description = "Azure region"
  default     = "France Central"
}

# Gallery Configuration
variable "gallery_name" {
  type        = string
  description = "Nazwa wspólnej galerii obrazów (Azure Compute Gallery) z lab 2"
  default     = "gal_labs_26"
}

variable "image_name" {
  type        = string
  description = "Definicja obrazu w galerii (lab 2) i nazwa obrazu zarządzanego"
  default     = "img-lab007-base"
}

variable "image_version" {
  type        = string
  description = "Version of the image in Shared Image Gallery"
  default     = "1.0.0"

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+$", var.image_version))
    error_message = "Image version must use MAJOR.MINOR.PATCH format."
  }
}

# VM Configuration
variable "vm_prefix" {
  type        = string
  description = "Obciążenie (CAF) w nazwach zasobów tymczasowych Packera"
  default     = "lab007a"
}

# Ograniczenia: konta studenckie mają limit vCPU (quota) per rodzina SKU, często 0 poza rodziną B
# (błąd QuotaExceeded, np. dla Standard_D2ads_v5); sprawdzenie: az vm list-usage -l francecentral.
# Standard_B2ats_v2 ma 1 GiB RAM -- budowa trwa dłużej; przy braku pamięci użyj Standard_B2als_v2.
variable "vm_size" {
  type        = string
  description = "Rozmiar tymczasowej VM budującej obraz"
  default     = "Standard_B2ats_v2"
}

variable "os_disk_size_gb" {
  type        = number
  description = "OS disk size in GB"
  default     = 30
  validation {
    condition     = var.os_disk_size_gb >= 30
    error_message = "OS disk size must be at least 30 GB."
  }
}

variable "disk_additional_size" {
  type        = list(number)
  description = "Data disk sizes in GB"
  default     = []
}

# Base Image Parameters
variable "base_image_params" {
  type = object({
    os_type         = string,
    image_publisher = string,
    image_offer     = string,
    image_sku       = string,
    image_version   = string
  })
  default = {
    os_type         = "Linux",
    image_publisher = "Debian",
    image_offer     = "debian-13",
    image_sku       = "13-gen2", # generacja 2 -- jak definicja obrazu w galerii (V2)
    image_version   = "latest"
  }
}

# SSH Configuration
variable "ssh_public_key_path" {
  type        = string
  description = "Path to SSH public key file"
  default     = "~/.ssh/id_ed25519_az.pub"
}

# End of Life Configuration
variable "image_end_of_life_months" {
  type        = number
  description = "Number of months until image end of life"
  default     = 6
}

# Recommended VM Specifications
variable "image_recommended_specs" {
  type = object({
    cpu = object({
      min = number
      max = number
    })
    mem = object({
      min = number
      max = number
    })
  })
  description = "Recommended VM specifications for CPU (vCPUs) and memory (GB)"
  default = {
    cpu = {
      min = 1
      max = 4
    }
    mem = {
      min = 1
      max = 8
    }
  }
}

locals {
  ssh_public_key = (
    fileexists(pathexpand(var.ssh_public_key_path))
    ? file(pathexpand(var.ssh_public_key_path))
    : ""
  )
}
