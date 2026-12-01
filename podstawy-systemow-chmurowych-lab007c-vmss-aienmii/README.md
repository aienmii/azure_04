# lab007c-vmss -- Load Balancer, VMSS Flexible i autoskalowanie

## Wymagania

* OpenTofu >= 1.10
* Azure CLI zainstalowany i skonfigurowany
* Zasoby z Laboratorium 2 (`lab002-common-resources`): grupa `rg-labs-vm-26`,
  wspólna sieć `vnet-common-26` (podsieć `snet-labs-a`), zdalny stan `sttfstate26<id>`
* Obraz instancji (zmienna `image_source`): `own` (domyślnie) -- własny obraz `img-lab007-base`
  z Laboratorium 7a; `shared` -- obraz prowadzącego (`shared_image_id`); `platform` -- obraz
  Debian 13 z Marketplace, gdy obraz własny nie jest dostępny
* Zmienne środowiskowe: `ARM_SUBSCRIPTION_ID`, `TF_VAR_student_id`

## Struktura projektu

```bash
.
├── jumphost.tf            # Jump host (SSH do instancji VMSS)
├── vmss.tf                # VM Scale Set
├── lb.tf                  # Load Balancer (lbe-lab007c-26) i publiczny IP
├── monitoring.tf          # Diagnostyka Load Balancera (Log Analytics)
├── autoscale.tf           # Reguły autoskalowania (as-lab007c-26)
├── variables.tf           # Zmienne wejściowe
├── outputs.tf             # Dane wyjściowe
├── locals.tf              # Nazwy zasobów (CAF)
├── data.tf                # Grupa zasobów i wspólna sieć z lab 2
├── naming.tf              # Konwencja nazw (szablon kursu)
├── backend.tf             # Zdalny stan (szablon kursu)
├── versions.tf            # Konfiguracja OpenTofu i providerów
└── README.md              # Ta dokumentacja
```

---
<!-- BEGIN_TF_DOCS -->

<!-- END_TF_DOCS -->
