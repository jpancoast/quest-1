# GCP port of the AWS IaC stacks

**Last updated:** 2026-11-29
**Tooling:** OpenTofu only (`tofu`), never `terraform`. No `tofu apply`/`destroy` without explicit approval.

## Goal

Recreate each AWS stack under `iac/aws/<stack>/` as an equivalent GCP stack under
`iac/gcp/<stack>/`, using community modules (`terraform-google-modules/*`) where available.

| AWS stack | GCP stack | Status |
|---|---|---|
| `iac/aws/network` | `iac/gcp/network` | Written, `tofu validate` passes, never planned or applied |
| `iac/aws/security` | `iac/gcp/security` | Not started |
| `iac/aws/service` | `iac/gcp/service` | Not started |

## iac/gcp/network: current state

Files: `provider.tf`, `variables.tf`, `terraform.tfvars`, `data.tf`, `locals.tf`, `main.tf`, `outputs.tf`.

How each AWS piece maps to GCP:

| AWS | GCP |
|---|---|
| `hashicorp/subnets/cidr` | Same module, base `10.0.0.0/16`, `/24` subnets |
| `terraform-aws-modules/vpc/aws` | `terraform-google-modules/network/google` `~> 10.0`, custom-mode VPC, `routing_mode = "REGIONAL"` |
| IGW + public route table | The module's default `0.0.0.0/0` route to the default internet gateway |
| NAT gateway (`enable_nat_gateway`) | `terraform-google-modules/cloud-router/google` `~> 7.0` + Cloud NAT. Created via `count` only when the flag is true, and only NATs the private subnet (`LIST_OF_SUBNETWORKS`) |
| S3 backend + DynamoDB locks | GCS backend, `prefix = "iac/gcp/network"`. Bucket is supplied at init (partial config). GCS locks natively |
| `default_tags` | `default_labels` (values limited to lowercase letters, digits, `_` and `-`, so repo/path are shortened) |
| `us-east-1` | `us-east1` |

### Design decisions

- **One public and one private subnet, not one per AZ.** GCP subnets are regional and span every zone.
  The AWS variable `num_azs_to_use` became `num_zones_to_use`. It only feeds the `zone_names` output for
  downstream stacks and does not change the subnet count.
- **Public vs. private:** GCP has no subnet-level distinction. "Public" means instances may have external IPs.
  "Private" has Private Google Access on (`subnet_private_access = "true"`) and gets Cloud NAT when enabled.
- **Subnet names:** `<vpc_name>-<region>-<private|public>`, e.g. `quest-vpc-us-east1-private`.
- **No firewall rules** in this stack. They belong in the GCP equivalent of `iac/aws/security`.

### Verified

Run on a scratchpad copy so no `.terraform/` was written into the repo:

```sh
tofu fmt -check
tofu init -backend=false   # resolved google / google-beta v6.50.0
tofu validate              # Success
```

One known warning comes from inside the network module itself (deprecated `numeric_id` in its
`network` output). It is harmless and is not ours to fix.

## Blockers

1. **`project_id` is not set.** It is commented out in `iac/gcp/network/terraform.tfvars`.
2. **No GCS state bucket yet.** One needs to be created, then pass its name at init time.

## Next steps

1. Set `project_id` in `iac/gcp/network/terraform.tfvars`.
2. Create the GCS state bucket (versioning on), then
   `tofu init -backend-config="bucket=<bucket>"` in `iac/gcp/network`.
3. `tofu plan` the network stack and review it. **`tofu apply` needs approval.**
4. Port `iac/aws/security` → `iac/gcp/security` (security groups → VPC firewall rules, probably
   `terraform-google-modules/network/google//modules/firewall-rules`).
5. Port `iac/aws/service` → `iac/gcp/service`. Read the AWS stack first to choose the GCP service
   (Cloud Run, GKE, or a MIG).
6. Decide how downstream GCP stacks read network outputs (`terraform_remote_state` on GCS, or data sources).
   The AWS stacks currently don't use remote state.

## Resuming

Ask Claude to "read `iac/gcp/PROJECT.md` and continue from Next steps".
