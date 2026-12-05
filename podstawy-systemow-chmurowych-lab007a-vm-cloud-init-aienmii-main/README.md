# Maszyna wirtualna: cloud-init, Spot i własny obraz

OpenTofu deploys Debian 13 into the shared `vnet-common-26` / `snet-labs-a` network. It supports
the two lab paths: provision packages with cloud-init from Marketplace, or use a prebuilt image
from the shared Azure Compute Gallery and keep cloud-init limited to VM-specific setup.

## Requirements

- OpenTofu >= 1.10 and Azure CLI (`az login`)
- Existing `rg-labs-vm-26`, `rg-common-26`, shared VNet/subnet, and storage resources from lab 2
- SSH public key at `~/.ssh/id_ed25519_az.pub`
- `ARM_SUBSCRIPTION_ID` and `TF_VAR_student_id` in the environment
- For the custom-image path, a published `img-lab007-base` version in `gal_labs_26`

`allowed_ssh_cidr` is required. Set it to your current public IP in CIDR form (for example
`203.0.113.10/32`); SSH is not opened to the whole Internet. The VM's public IP remains
zone-redundant while the VM and optional data disk use the selected availability zone.

## Deploy

```bash
export ARM_SUBSCRIPTION_ID="<subscription-id>"
export TF_VAR_student_id="g14k01n123456"
export TF_VAR_allowed_ssh_cidr="<your-public-ip>/32"

tofu init
tofu plan
tofu apply
curl "http://$(tofu output -raw vm_public_ip)"
ssh -i ~/.ssh/id_ed25519_az azureuser@"$(tofu output -raw vm_public_ip)"
```

The default path uses Debian 13 from Marketplace and installs the tools, Azure CLI, Docker,
and nginx using `cloud-init.yaml`. The optional data disk defaults to 16 GB; set
`-var=data_disk_size_gb=0` to omit it. Disk formatting is guarded so a filesystem is not
recreated on reboot.

### Optional Spot VM

Spot capacity may be unavailable to student subscriptions and can be evicted. Enable it only
after checking regional availability:

```bash
tofu apply -var='use_spot=true'
```

### Use the Packer image

After building and publishing an image in lab 007b, deploy with the gallery image and minimal
VM-specific cloud-init:

```bash
tofu plan -var='use_custom_image=true'
tofu apply -var='use_custom_image=true'
```

This requires at least one version of `img-lab007-base` in `gal_labs_26`. `cloud-init-dd.yaml`
only mounts the optional data disk and inserts the VM's metadata IP addresses into the nginx page.

### Optional Entra ID SSH login

The standard SSH key remains enabled. To also grant VM administrator login through Entra ID,
provide a user or group object ID; the deployer needs permission to create the role assignment:

```bash
tofu apply -var='entra_login_object_id=<object-id>'
```

## Validation and cleanup

The GitHub Actions workflow runs formatting, initialization without a remote backend, and
OpenTofu validation. It does not deploy Azure resources.

Destroy the VM and its lab-owned resources when finished; the shared network and image gallery
are data sources and are not deleted:

```bash
tofu destroy
```

VM compute, disks, and public IP incur charges. Spot VMs may be interrupted; deallocation stops
compute charges but storage charges continue.
