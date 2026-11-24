# Obraz VM (Debian 13) budowany Packerem

Konfiguracja HashiCorp Packer tworzy obraz Debian 13 z podstawowymi narzędziami i publikuje go
jako wersję w galerii `gal_labs_26` (definicja `img-lab007-base`, Laboratorium 2).
Proces: tymczasowa VM, instalacja oprogramowania, czyszczenie, generalizacja, wersja obrazu.

## Wymagania

* Packer >= 1.10, Azure CLI po `az login`, Python 3 (do sortowania wersji semantycznych)
* Klucz SSH Ed25519: `~/.ssh/id_ed25519_az.pub`
* Grupa zasobów `rg-labs-vm-26` i galeria z definicją obrazu (`gallery.tf` w
  `lab002-common-resources`)
* Zmienne środowiskowe: `ARM_SUBSCRIPTION_ID`, `TF_VAR_student_id`

## Struktura

```text
.
├── versions.pkr.hcl      # Packer i pluginy
├── variables.pkr.hcl     # Zmienne (galeria, obraz, wersja, rozmiar VM)
├── sources.pkr.hcl       # Źródło azure-arm i docelowa galeria
├── builds.pkr.hcl        # Provisionery (instalacja, czyszczenie)
├── build-image.sh        # Budowa z automatycznym podniesieniem wersji
└── scripts/              # setup-system.sh, setup-ssh-key.tpl.sh, cleanup.sh
```

Uwierzytelnianie odbywa się przez Azure CLI (`use_azure_cli_auth = true`). Build wymaga
uprawnień do utworzenia tymczasowych zasobów w `rg-labs-vm-26` i publikacji wersji obrazu
w galerii. Klucz publiczny trafia do konta `root` zgodnie z wymaganiami laboratorium; nie
przekazuj do Packera ani nie umieszczaj w obrazie klucza prywatnego.

## Zawartość obrazu

* narzędzia systemowe: `curl`, `wget`, `bash`, `openssh-client`, `ca-certificates`
* narzędzia deweloperskie i diagnostyczne: `git`, `vim`, `jq`, `htop`, `net-tools`
* `python3`, `python3-pip`, `nginx`, Azure CLI

## Budowanie

```bash
export ARM_SUBSCRIPTION_ID="<subscription-id>"
export TF_VAR_student_id="g14k01n123456"
az login

packer init .
packer fmt -check .
packer validate .
packer build .                                  # wersja z variables.pkr.hcl (1.0.0)
packer build -var image_version=1.0.1 .         # inna wersja
./build-image.sh                                # kolejna wersja patch wyliczona z galerii
```

`build-image.sh` sprawdza uwierzytelnienie i wymagane narzędzia, wybiera następną wersję
semantycznie (także poprawnie po `1.0.9`), waliduje szablon i buduje bez nadpisywania
istniejącej wersji. Skrypt działa na macOS i Linux. Po udanym buildzie ustawia koniec
życia wersji za sześć miesięcy.

Wynik (nazwa, wersja, identyfikator) wyświetla Packer na końcu; lista wersji:

```bash
az sig image-version list --gallery-name gal_labs_26 --gallery-image-definition img-lab007-base \
  --resource-group rg-common-26 --query "[].name" -o tsv
```

## Użycie obrazu

Obraz z galerii wskazuje się w OpenTofu źródłem `azurerm_shared_image_version` (wersja `latest`)
i argumentem `source_image_id` maszyny (patrz `lab007a-vm-cloud-init`, `use_custom_image=true`).

## Koszty

Tymczasowa VM i jej zasoby są usuwane po budowie, a płatne jest tylko przechowywanie wersji
obrazu w galerii. Nieużywane wersje warto usuwać.
