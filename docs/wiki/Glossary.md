# Glossary

The words, defined once.

> **Purpose:** one definition each, in plain language.

| Time | Level | You need first |
| --- | --- | --- |
| 10 minutes | Novice | Nothing |

- **Apply** — the Terraform command that makes the API calls to reach the declared state.
- **Backend** — where Terraform keeps its state. Local means a file; S3 means a bucket.
- **CIDR** — the notation for an address range, for example `10.20.0.0/16`. The number after the slash is how many bits are fixed: bigger number, smaller range.
- **Drift** — the difference between what the state says exists and what the cloud actually has, caused by changes made outside Terraform.
- **HCL** — HashiCorp Configuration Language, the language `.tf` files are written in.
- **IAM** — AWS Identity and Access Management: roles and policies that say who can do what.
- **Import** — the Terraform command that adopts an existing cloud resource into state.
- **LocalStack** — the mock AWS cloud these labs run against, on `http://localhost:4566`.
- **Lock** — a DynamoDB item that stops two writers changing the same state file at once.
- **Module** — a directory of `.tf` files with declared inputs and outputs, called like a function.
- **Moved block** — a declaration that a resource changed address in code, so Terraform updates the state instead of destroying and recreating it.
- **Plan** — the diff Terraform shows before applying: what would be created, changed, or destroyed.
- **Provider** — a plugin that translates Terraform's declarations into API calls for one platform. These labs use the AWS provider.
- **Resource** — one thing Terraform manages, for example an S3 bucket or a VPC.
- **State** — the JSON record of what Terraform manages: the real IDs the cloud assigned and the attributes it read back.
- **Variable** — an input to a configuration or a module. Set by defaults, `.tfvars` files, or `-var`.
- **VPC** — a Virtual Private Cloud: an isolated private network inside AWS, with its own subnets and routing.
- **Workspace** — a named state file inside one backend, so one directory can build two environments.
