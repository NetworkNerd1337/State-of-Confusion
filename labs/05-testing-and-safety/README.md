# Lab 05 — Testing and Safety

## Objective

Prove your infrastructure works before it ships: unit tests with `terraform test`, policy scans with Checkov, drift detection against the live mock cloud, importing resources Terraform did not create, and a pipeline that plans on every pull request.

## What you will learn

- `terraform test`: unit tests for modules, run against mock providers
- Checkov: a policy scanner, and how to read its findings instead of fearing them
- Drift: what happens when someone changes the cloud outside Terraform
- `terraform import`: adopting a resource that already exists
- Plan-on-PR: the pipeline that reviews infrastructure like code

## Prerequisites

- Lab 03 done: you can build the VPC module
- Lab 04 done: you know what remote state and locking are
- Checkov installed: `pip install checkov==3.4.12` (Python 3.11+, checked in Lab 00)

## Steps

### 1. Run the module tests

This directory ships tests for the VPC module in `tests/vpc.tftest.hcl`. They run against mock providers — no LocalStack, no cloud, no state. The mock answers API calls with fixed values, so the test proves the module's logic (the CIDR math, the subnet counts, the outputs) without proving anything about the cloud. That split matters: unit tests prove your code; applies prove the cloud.

```bash
cd labs/05-testing-and-safety
terraform init -backend=false
terraform test
```

Example output:

```text
tests/vpc.tftest.hcl... in progress
  run "vpc_module_outputs"... pass
  run "vpc_module_custom_cidr"... pass

Success! 2 passed, 0 failed.
```

Now break one on purpose. In `tests/vpc.tftest.hcl`, change the first assertion's expected CIDR from `10.20.0.0/16` to `10.99.0.0/16` and run `terraform test` again. It fails with the assertion's error message — which is the point of writing the message well. Revert it.

### 2. Scan with Checkov

Checkov reads your `.tf` files and checks them against hundreds of policy rules — encryption on, public access blocked, no open security groups. Run it on this directory:

```bash
checkov -d . --framework terraform
```

It prints one line per check. Some pass, some fail. The failures on a first run include checks like these (the exact list depends on the Checkov version; the names are what matter):

| Check | What it wants |
| --- | --- |
| `CKV_AWS_145` | S3 buckets encrypted with KMS |
| `CKV2_AWS_6` | S3 buckets have a public access block |
| `CKV_AWS_260` | No security group allows ingress from `0.0.0.0/0` to port 80 |
| `CKV2_AWS_11` | VPC flow logging enabled |
| `CKV_AWS_144` | S3 cross-region replication enabled |

Read each one before deciding what to do about it. A scanner is not a verdict — it is a list of questions, and some of the answers are "yes, on purpose".

### 3. Fix what is actually wrong, accept the rest

Two of the findings are real bugs in the making, and this lab's `main.tf` already contains their fixes — a KMS key with server-side encryption on the data bucket, and a public access block on it. The key is done properly, not just present: key rotation is on (`CKV_AWS_7`) and it carries an explicit key policy instead of relying on the invisible default (`CKV2_AWS_64`). To see the loop work, comment those two resources out, scan again, and watch `CKV_AWS_145` and `CKV2_AWS_6` fail. Then uncomment them and scan again: both pass.

The rest are accepted risks, and the pipeline records them as skipped checks with a reason each:

- `CKV_AWS_144` (replication) and `CKV2_AWS_61` (lifecycle): a lab bucket in one region, with no second region to replicate to.
- `CKV_AWS_18` (access logging) and `CKV2_AWS_62` (event notifications): no log bucket and no subscriber exist in this lab.
- `CKV_AWS_260` (public ingress on port 80) and `CKV_AWS_382` (egress to `0.0.0.0/0`): the web security group allows web traffic in and answers out — that is what a web security group is for.
- `CKV2_AWS_12` (default security group): LocalStack's default group, not managed by this code.
- `CKV2_AWS_11` (flow logs): no log destination exists in the mock cloud.
- `CKV2_AWS_5` (unattached security group): no instances exist yet to attach it to.
- `CKV_AWS_130` (public IP assignment): public subnets assign public IPs by design.

Skipping a check is a decision, and decisions belong in the open — in the pipeline file, next to the check — not hidden. If a skip has no reason, it is not accepted risk; it is a hole.

### 4. Watch drift happen

Apply the lab, then change something outside Terraform:

```bash
terraform apply
aws --endpoint-url http://localhost:4566 s3api put-bucket-versioning \
  --bucket soc-dev-lab05-data --versioning-configuration Status=Suspended
terraform plan
```

The plan shows Terraform proposing to turn versioning back on. That is drift detection: the state said `Enabled`, the cloud said `Suspended`, and the plan is the diff between the two. Apply it to restore the declared state, and the drift is gone.

Drift is normal. Humans click things, other tools change things, LocalStack restarts forget things. The question is never "will it drift" — it is "how fast do you notice". A plan that runs on a schedule answers that question; Lab 06's pipeline is where the schedule lives.

### 5. Import a resource Terraform did not create

Make a bucket outside Terraform, then adopt it:

```bash
aws --endpoint-url http://localhost:4566 s3api create-bucket --bucket soc-dev-orphan
```

Add this block to `main.tf`:

```hcl
resource "aws_s3_bucket" "orphan" {
  bucket = "soc-dev-orphan"
}
```

Then import it into the state:

```bash
terraform import aws_s3_bucket.orphan soc-dev-orphan
terraform plan
```

The plan shows no changes — Terraform now manages a bucket it did not create. Import is how real teams adopt real infrastructure: the cloud already has it, Terraform just starts tracking it. The block you wrote by hand has to match reality, or the next plan will try to "fix" the differences — which is why the usual flow is import first, then `terraform plan`, then adjust the block until the plan is empty.

Destroy the lab when you are done:

```bash
terraform destroy
```

### 6. Put the plan in a pipeline

This directory ships `pipeline.yml`, a GitHub Actions workflow that runs on every pull request touching this lab or the modules: format check, validate, `terraform test`, Checkov with the accepted-risk skips, and a `plan` against a LocalStack service container. It never applies anything — a plan that fails the gates never reaches a human, and a plan that passes them still waits for a person to run the apply.

To use it, copy it into your fork and add your LocalStack auth token as a repository secret named `LOCALSTACK_AUTH_TOKEN` (Settings → Secrets and variables → Actions). Then open a pull request that touches a `.tf` file in this lab and watch the plan appear as a check on the PR.

## Expected output

- `terraform test` reports 2 passed, 0 failed — and a deliberately broken assertion fails with your error message
- Checkov reports `CKV_AWS_145` and `CKV2_AWS_6` failing with the fixes commented out, passing with them in
- `terraform plan` after the out-of-band change proposes restoring versioning
- `terraform import` adopts the orphan bucket and the next plan is empty
- A pull request shows a green plan check from the pipeline

## Check your work

- [ ] You can explain what `terraform test` proves and what it cannot prove
- [ ] You ran Checkov, read at least three findings, and decided fix vs. accept for each
- [ ] You saw drift in a plan and restored the declared state
- [ ] You imported a resource and got an empty plan afterwards
- [ ] You can say why the pipeline plans but never applies
- [ ] The lab is destroyed
