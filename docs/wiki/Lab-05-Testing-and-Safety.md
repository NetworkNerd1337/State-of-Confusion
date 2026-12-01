# Lab 05 — Testing and Safety

Prove your infrastructure works before it ships: unit tests with `terraform test`, policy scans with Checkov, drift detection against the live mock cloud, importing resources Terraform did not create, and a pipeline that plans on every pull request.

> **Purpose:** a plan nobody reviewed is a change nobody approved.

| Time | Level | You need first |
| --- | --- | --- |
| 1 hour | Intermediate | [Lab 04 — State](Lab-04-State) |

## What each check proves

| Check | What it proves | What it cannot prove |
| --- | --- | --- |
| `terraform test` | The module's logic — CIDR math, subnet counts, outputs | Anything about the cloud |
| Checkov | The code follows policy — encryption on, public access blocked | Whether the policy is the right policy |
| `terraform plan` | The diff between what you want and what exists | Whether you want the right thing |
| Drift detection | Something changed outside Terraform | Who changed it, or why |

Unit tests prove your code; applies prove the cloud. Both, or neither is enough.

## Fix vs. accept

A scanner is not a verdict — it is a list of questions. Two findings in this lab are real bugs (no KMS encryption, no public access block), and the lab's `main.tf` already contains their fixes. The rest are accepted risks: cross-region replication for a single-region lab bucket, access logging with no log bucket, the web security group's intentional public ingress. Skipping a check is a decision, and decisions belong in the open — in the pipeline file, next to the check — not hidden. A skip with no reason is not accepted risk; it is a hole.

## Drift is normal

Humans click things, other tools change things, LocalStack restarts forget things. The question is never "will it drift" — it is "how fast do you notice". A plan that runs on a schedule answers that question.

## The pipeline

`pipeline.yml` in the lab directory runs on every pull request touching the lab or the modules: format check, validate, `terraform test`, Checkov with the accepted-risk skips, and a `plan` against a LocalStack service container. It never applies anything. A plan that fails the gates never reaches a human, and a plan that passes them still waits for a person to run the apply.

The full steps, with the test file, the Checkov loop, the drift demo, and the import exercise, are in the [lab README](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/labs/05-testing-and-safety/README.md).

**Next:** [Lab 06 — Teams and Scale](Lab-06-Teams-and-Scale)
