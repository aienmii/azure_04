# naming.tf -- konwencja nazw i tagów kursu (edycja 2026/27). Kopiowany BEZ ZMIAN
# do każdego repo labu z _template/ -- nie edytować per-lab.
#
# Logika nazw/tagów zależna od workload żyje w module tf-naming (Laboratorium 2,
# lab002-naming-module, publikowanym jako OCI) -- jedno źródło prawdy, konwencja opisana
# tam. Wyjątek: rg/common liczone TUTAJ lokalnie, bo backend.tf potrzebuje ich przed
# `tofu init`, a "early evaluation" bloku backend dopuszcza tylko var.*/local.*, nie
# module.* (patrz backend.tf).
#
# W locals.tf labu ustaw: lab (3 cyfry), workload (kebab-case), workload_short
# (skrót lub null -- tylko gdy workload nie mieści się w limicie nazwy).

variable "student_id" {
  description = <<-EOT
  Identyfikator studenta: g<grupa>k<podgrupa>n<6 ostatnich cyfr indeksu>,
  np. g14k01n123456. Zapewnia unikalność nazw globalnych (SA, KV, ACR, Function App).
  Najwygodniej ustawić raz w powłoce: export TF_VAR_student_id=g14k01n123456
  EOT
  type        = string
  nullable    = false
  validation {
    condition     = can(regex("^g[0-9]{1,2}k[0-9]{2}n[0-9]{6}$", var.student_id))
    error_message = "Format: g<grupa>k<podgrupa>n<6 ostatnich cyfr indeksu>, np. g14k01n123456."
  }
}

locals {
  year     = "2026"
  yy       = substr(local.year, 2, 2) # "26" -- rok w nazwach zasobów
  sid      = var.student_id
  subgroup = regex("k[0-9]{2}", local.sid) # "k00".."k05" -- k00 = zasoby niezwiązane z grupą

  # Grupy zasobów (RG) -- wspólne dla kilku labów, tworzone w lab 2. Liczone lokalnie
  # (nie przez moduł): backend.tf odwołuje się do rg.common przed `tofu init`.
  rg = {
    common     = "rg-common-${local.yy}"
    basic      = "rg-labs-basic-${local.yy}"
    function   = "rg-labs-function-${local.yy}"
    vm         = "rg-labs-vm-${local.yy}"
    advanced   = "rg-labs-advanced-${local.yy}"
    industry40 = "rg-labs-industry40-${local.yy}"
  }

  # Zasoby wspólne (lab 2) -- do odczytu przez bloki data w kolejnych labach. Liczone
  # lokalnie: backend.tf odwołuje się do common.st_tfs przed `tofu init`.
  common = {
    kv = "kv-main${local.yy}-${local.sid}"
    # Lab 2's existing state account uses only the final six index digits.
    st_tfs     = "sttfstate${local.yy}${substr(local.sid, length(local.sid) - 6, 6)}"
    vnet       = "vnet-common-${local.yy}"
    cr         = "crcommon${local.yy}${local.sid}"
    id_pull    = "id-acrpull-${local.yy}"
    gallery    = "gal_labs_${local.yy}" # snake_case: galeria nie dopuszcza '-'
    image_base = "img-lab007-base"      # definicja obrazu bazowego w galerii (Packer i VM 7a, VMSS 7c)
    log        = "log-common-${local.yy}"
  }
}

module "naming" {
  source = "oci://ghcr.io/pk-cloud-basics-2026-27/tf-naming?tag=v1.0.1"

  student_id     = var.student_id
  lab            = local.lab
  workload       = local.workload
  workload_short = local.workload_short
  year           = local.year
}

locals {
  course = module.naming.tags.course # zgodność wsteczna -- kilka labów odwołuje się wprost
  wl     = module.naming.wl
  tags   = merge(module.naming.tags, { subgroup = local.subgroup }) # separacja grup (g14k00..k05)
  names  = module.naming.names
}

output "naming" {
  description = "Nazwy zasobów labu wg konwencji kursu"
  value       = local.names
}
