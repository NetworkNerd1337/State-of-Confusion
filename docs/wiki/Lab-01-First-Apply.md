# Lab 01 — First Apply

Create your first real resource with Terraform: one S3 bucket in LocalStack. Then read the state file and see exactly what Terraform recorded.

> **Purpose:** learn the loop — init, plan, apply, destroy — on the smallest useful thing.

| Time | Level | You need first |
| --- | --- | --- |
| 30 minutes | Novice | [Lab 00 — Setup](Lab-00-Setup) |

## The loop

Every Terraform workflow, in every lab, in every team, is these four commands:

1. **`terraform init`** — downloads the provider plugin. Nothing is created.
2. **`terraform plan`** — shows what would change. Read it every time; it is the contract.
3. **`terraform apply`** — makes the API calls and writes the state.
4. **`terraform destroy`** — deletes what the state tracks.

The lab's four files each do one job: `versions.tf` points the provider at LocalStack, `main.tf` declares the bucket, `variables.tf` holds the inputs, `outputs.tf` prints the results. Only the provider block is LocalStack-specific — the resource is identical to what you would write against real AWS.

## What state is

After the apply, `terraform.tfstate` sits in the lab directory as JSON. It records the bucket's real ID and every attribute Terraform read back. On the next plan, Terraform compares your files against that state to work out what changed.

Two rules for the whole series:

- **State is the source of truth for Terraform.** The files say what you want; the state says what exists.
- **Never hand-edit the state file.** Lab 06 shows the safe ways to fix it.

## Gotchas

- **Bucket names are globally unique on real AWS.** In LocalStack any name works, but keep the habit: the lab's validation block rejects names that would fail on real AWS.
- **A plan you did not read is a change you did not approve.** The lab makes you read it before every apply, and that habit is the point.

The full steps, with the plan output and the state inspection, are in the [lab README](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/labs/01-first-apply/README.md).

**Next:** [Lab 02 — Variables and Modules](Lab-02-Variables-and-Modules)
