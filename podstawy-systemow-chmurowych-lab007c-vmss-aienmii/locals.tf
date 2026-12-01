locals {
  # Wartości labu wymagane przez naming.tf
  lab            = "007c"
  workload       = "vmss"
  workload_short = null # skrót, gdy workload nie mieści się w limicie nazwy (naming.tf)

  project_name = var.project

  project_tags = merge(local.tags, {
    project = var.project
  })

  # ID obrazu instancji: własny (lab 7a), udostępniony przez prowadzącego lub null (platform)
  source_image_id = {
    own      = try(data.azurerm_shared_image_version.own[0].id, null)
    shared   = var.shared_image_id
    platform = null
  }[var.image_source]

  # Konfiguracja VM Scale Set
  vmss_name = "vmss-${local.wl}-${local.yy}"
  nsg_name  = "nsg-${local.wl}-${local.yy}"

  # Konfiguracja jump hosta (jedyna maszyna z publicznym adresem IP)
  jump_vm_name  = "vm-${local.wl}-jump-${local.yy}"
  jump_nic_name = "nic-${local.wl}-jump-${local.yy}"
  jump_pip_name = "pip-${local.wl}-jump-${local.yy}"
  jump_nsg_name = "nsg-${local.wl}-jump-${local.yy}"

  # Konfiguracja Load Balancer
  lb_name       = "lbe-${local.wl}-${local.yy}"
  lb_pip_name   = "pip-${local.wl}-lbe-${local.yy}"
  lb_be_name    = "backend-pool"
  lb_probe_name = "probe-http"
  lb_rule_name  = "rule-http"

  # Konfiguracja Auto Scaling
  autoscale_name = "as-${local.wl}-${local.yy}" # brak skrótu CAF dla autoscale -- odstępstwo

  # Konfiguracja dashboardu (brak skrótu CAF dla dashboardu portalu -- odstępstwo)
  dashboard_name = "dash-${local.wl}-${local.yy}"

  # Konfiguracja diagnostyki Load Balancera
  lb_diagnostic_name = "diag-${local.lb_name}" # diag-<nazwa zasobu>
}
