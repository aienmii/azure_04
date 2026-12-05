locals {
  # Wartości labu wymagane przez naming.tf
  lab            = "007a"
  workload       = "vm"
  workload_short = null # skrót, gdy workload nie mieści się w limicie nazwy (naming.tf)

  project_name = var.project

  project_tags = merge(local.tags, {
    project = var.project
  })

  # Konfiguracja VM
  vm_name = "vm-${local.wl}-${local.yy}"

  # Konfiguracja sieci
  nsg_name = "nsg-${local.wl}-${local.yy}"
  nic_name = "nic-${local.wl}-${local.yy}"
  pip_name = "pip-${local.wl}-${local.yy}"

  # Konfiguracja dysków
  data_disk_name = "disk-${local.wl}-data-${local.yy}"
}
