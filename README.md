# terraform.infra.azure.learning.vnet

A small learning project that demonstrates **Azure Virtual Network (VNet) peering** with Terraform.
It follows the walkthrough in this video: <https://www.youtube.com/watch?v=NFi4XIFSJqc&t=2050s>

> **Learning sample only.** The VM admin password is hard-coded in `vm.tf` for simplicity. Never do this in real
> infrastructure; use SSH keys, Azure Key Vault, or a sensitive variable instead.

## What it builds

```
Resource group: vnet-resource-group (canadacentral)
│
├── peer1-vnet  10.0.0.0/16 ── peer1-subnet 10.0.0.0/24 ── peer1-nic ── peer1-vm
│        ▲
│        │  VNet peering (both directions)
│        ▼
└── peer2-vnet  10.1.0.0/16 ── peer2-subnet 10.1.0.0/24 ── peer2-nic ── peer2-vm
```

Once peered, the two VNets behave as one network for private traffic: `peer1-vm` can reach `peer2-vm` by its private IP
(and vice versa) over the Microsoft backbone, with no gateway or public internet involved.

## VNet peering concepts

- **Peering is two one-way links.** Each VNet needs its own peering resource pointing at the other
  (`vnet1-to-vnet2` and `vnet2-to-vnet1`). If only one exists, the status stays `Initiated` and traffic does not flow.
  When both exist the status becomes `Connected`.
- **Address spaces must not overlap.** That is why the VNets use `10.0.0.0/16` and `10.1.0.0/16`.
- **Peering is not transitive.** If A is peered with B and B with C, A cannot reach C unless A and C are peered too (or
  traffic goes through a hub/NVA/gateway).
- Peering works across regions (global peering), subscriptions, and tenants, with extra permissions in the latter cases.
- NSGs and route tables still apply, and traffic is not encrypted by peering itself.

## File guide

| File | Purpose |
|------|---------|
| `provider.tf` | Terraform version (>= 1.9.0), the `azurerm` provider (pinned to 5.15.0), and the required `features {}` block. |
| `network.tf` | Resource group, two VNets with one subnet each, and the two peering resources. |
| `vm.tf` | A NIC and an Ubuntu 22.04 VM in each subnet (`peer1-vm`, `peer2-vm`) used to test connectivity. |
| `variables.tf` | Input variables (`environment`, `allowed_locations`, `storage_account_name`, `create_storage_account`). Currently mostly unused and left over from earlier exercises. |
| `local.tf` | `common_tags` local (environment, lob, stage), not yet applied to resources. |
| `output.tf` | Outputs the resource group name. |
| `terraform.tfvars` | Local variable values (git-ignored). |
| `.terraform.lock.hcl` | Provider version lock file (commit this one). |

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.9.0
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) and an Azure subscription

## Usage

```bash
az login
az account set --subscription "<subscription-id>"

terraform init
terraform plan
terraform apply
```

### Testing the peering

The VMs have no public IP, so use the portal's **Serial console** or **Run command** on `peer1-vm`
(user `testadmin`), then ping the private IP of `peer2-vm` (shown on `peer2-nic`, usually `10.1.0.4`):

```bash
ping 10.1.0.4
```

Check the peering status:

```bash
az network vnet peering list -g vnet-resource-group --vnet-name peer1-vnet -o table
```

Clean up when done to avoid charges:

```bash
terraform destroy
```

## Troubleshooting

**`SkuNotAvailable ... Standard_DS1_v2 ... CanadaCentral`.** The size has no capacity in that region. This project uses
`Standard_D2s_v7` with the Gen2 image `22_04-lts-gen2`. To see which sizes are open in your region:

```bash
az vm list-skus -l canadacentral --resource-type virtualMachines --query "[?restrictions==\`[]\`].name" -o tsv
```

If a size is unavailable, pick another size or change the `location` in `network.tf`. Ping may also be blocked if you
add NSG rules that deny ICMP.

## Terraform reference links

- Terraform docs: <https://developer.hashicorp.com/terraform/docs>
- AzureRM provider: <https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs>
  - [`azurerm_resource_group`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group)
  - [`azurerm_virtual_network`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network)
  - [`azurerm_subnet`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet)
  - [`azurerm_virtual_network_peering`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network_peering)
  - [`azurerm_network_interface`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_interface)
  - [`azurerm_virtual_machine`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_machine) (legacy; `azurerm_linux_virtual_machine` is the recommended replacement)
- Azure VNet peering overview: <https://learn.microsoft.com/azure/virtual-network/virtual-network-peering-overview>
- Azure VM size availability: <https://aka.ms/azureskunotavailable>
