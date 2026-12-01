# Verification

How this repository was verified, and what was not verified. Honest
claims only: anything marked as verified was run on this machine or read
from the project's own current documentation. Anything else is marked
as not verified.

## Versions

| Tool | Version used | How verified |
| --- | --- | --- |
| Terraform | 1.17.2 | Installed from HashiCorp's releases page, SHA256 checked against `terraform_1.17.2_SHA256SUMS` |
| AWS provider | 6.74.0 | Registry API, checked 2026-11-30 |
| Checkov | 3.4.12 | Installed from PyPI, `checkov --version` prints 3.4.12 |
| LocalStack image | 2026.11.1 | Docker Hub API, latest stable tag, checked 2026-11-30 |
| GitHub Actions `hashicorp/setup-terraform` | v4.0.1 | GitHub API, checked 2026-11-30 |
| GitHub Actions `actions/checkout` | v7 | Pinned in both workflows |

## Terraform validation

Every directory that contains `.tf` files was validated with
`terraform init -backend=false` and `terraform validate`, and every
directory passed `terraform fmt -check -recursive`. Full results:

| Directory | fmt | init + validate |
| --- | --- | --- |
| modules/s3-bucket | pass | pass — "Success! The configuration is valid" |
| modules/vpc | pass | pass — "Success! The configuration is valid" |
| labs/01-first-apply | pass | pass |
| labs/02-variables-and-modules | pass | pass |
| labs/03-networking | pass | pass |
| labs/04-state | pass | pass |
| labs/04-state/bootstrap | pass | pass |
| labs/05-testing-and-safety | pass | pass |
| labs/06-teams-and-scale | pass | pass |
| labs/capstone | pass | pass |

`terraform validate` proves the configuration is valid HCL against the
AWS provider 6.74.0. It does not prove the resources exist — that needs
LocalStack running, which this machine cannot do (see below).

The `versions.tf` provider block (endpoint overrides, `skip_*` flags,
`s3_use_path_style`) was validated live in `modules/vpc` against AWS
provider 6.74.0.

## `terraform test`

`labs/05-testing-and-safety/tests/vpc.tftest.hcl` was run with
`terraform test` and passed: both run blocks, 4 assertions, 0 failures.
The run used mock providers — no LocalStack needed.

## Checkov

Checkov 3.4.12 was run on a probe file and on the finished Lab 05
directory. Real findings observed on the modules:

- `s3-bucket`: CKV2_AWS_6 (public access block), CKV2_AWS_62 (event
  notifications), CKV_AWS_145 (KMS encryption), CKV_AWS_144
  (replication), CKV_AWS_18 (access logging), CKV2_AWS_61 (lifecycle).
- `vpc`: CKV_AWS_130 (public IP assignment), CKV_AWS_260 (security
  group ingress 0.0.0.0/0:80), CKV_AWS_382 (security group egress
  0.0.0.0/0:-1), CKV2_AWS_12 (default security group), CKV2_AWS_11
  (flow logs), CKV2_AWS_5 (security group unattached).

The Lab 05 `main.tf` fixes the findings the lab teaches as real
bugs — CKV_AWS_145 and CKV2_AWS_6 — and the KMS key behind the
encryption fix is itself done properly: rotation on (CKV_AWS_7) and
an explicit key policy (CKV2_AWS_64), both verified passing in the
same Checkov run. The pipeline skips the rest with named reasons in
`labs/05-testing-and-safety/pipeline.yml`.

## LocalStack free offering — what was verified

Every claim about LocalStack's free plan was read from LocalStack's own
official documentation (docs.localstack.cloud) on 2026-12-01, not from
memory:

- **Hobby (free) plan includes S3, DynamoDB, IAM, STS, Lambda, SQS,
  SNS, API Gateway, CloudFormation, KMS, SSM, Secrets Manager,
  CloudWatch, EventBridge, Step Functions, Kinesis, and EC2 mock/CRUD
  capability.** The EC2 docs state: "All plans, including Hobby,
  support the mock/CRUD capability." Source: the EC2 service page on
  docs.localstack.cloud, crawled 2026-12-01.
- **The Docker VM manager (real emulated EC2 instances) requires the
  Base plan or above.** On the Hobby plan, "EC2 always behaves like the
  Mock VM manager."
- **An auth token is required to run any edition since March 2026.**
  A free account at localstack.cloud issues one; no card is needed.
- **"Currently, LocalStack only supports the `default` security
  group"** (EC2 docs) — the labs never read or write the default
  security group, so this does not affect them.

Consequences for this series:

- Every service the labs use (S3, DynamoDB, IAM, STS, EC2 VPC/subnet/
  security-group CRUD) works on the free plan. **No Docker-provider
  swap was needed.** The EC2 instance gap is the only Pro-only piece
  the series touches, and no lab creates an instance.
- The labs document the mock limit honestly: the VPC, subnets, and
  security groups exist as API records, but LocalStack does not route
  packets between them and does not enforce security groups. The
  Terraform is real; the packets are not.
- The Docker provider is documented as the free alternative for real
  compute (a container instead of an instance), not as a required
  piece of any lab.

## YAML, shell, and text checks

- `yaml.safe_load` passes on every `.yml` file in the repository
  (CI workflows and `pipeline.yml`).
- `bash -n` passes on every `.sh` file (`check-env.sh`,
  `labs/capstone/verify.sh`).
- Grep clean for placeholder markers and attribution credits across
  every file.

## What was NOT verified

- **No live LocalStack run.** This machine cannot run a Docker daemon
  (dockerd dies on iptables/nft permissions in this sandbox), so no
  lab was executed end to end against LocalStack. The labs' commands,
  endpoints, and expected outputs come from LocalStack's and the AWS
  provider's documentation, not from observed runs. The README files
  label their example outputs as examples.
- **No live apply.** No resource was ever created in any cloud, real
  or mocked, during the writing of this repository.
- **No live `terraform test` against LocalStack.** The test file was
  run with mock providers only.
- **No live CI run.** The workflows are written to the same pattern as
  the two sibling repos' workflows, which are green on GitHub, but
  this repository's CI has not run yet — it runs on the first push.
- **No live wiki publish.** The workflow is self-contained and mirrors
  the sibling repos' published workflows, but the wiki repository does
  not exist until the first page is created in the Wiki tab.
