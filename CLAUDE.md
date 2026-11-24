# Infrastructure as code: OpenTofu only

This repo uses **OpenTofu** (`tofu`). Never use HashiCorp Terraform (`terraform`).

- Run `tofu init`, `tofu validate`, `tofu plan`, `tofu fmt`, etc. Never run the `terraform` binary, even for read-only commands. It writes state and backend metadata into `.terraform/` that `tofu` cannot always read back.
- Do not suggest `terraform ...` commands to the user. Use `tofu ...` in all docs, comments, scripts and CI.
- IaC lives under `iac/<cloud>/<stack>/` (e.g. `iac/aws/network/`).
- Do not run `tofu apply` or `tofu destroy` without explicit approval. `plan` is fine.
- To test config changes without touching the real backend or `.terraform/`, copy the stack to the scratchpad, replace the S3 backend/profile in `provider.tf`, and run `tofu init -backend=false` there.
