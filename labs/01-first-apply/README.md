# Lab 01 — First Apply

## Objective

Create your first real resource with Terraform: one S3 bucket in LocalStack. Then read the state file and see exactly what Terraform recorded about it.

## What you will learn

- The Terraform workflow: `init`, `plan`, `apply`, `destroy`
- What a resource block is and how it maps to a real API call
- What the state file is, where it lives, and what it records
- How to read a plan before you trust it

## Prerequisites

- Lab 00 done: `check-env.sh` reports 10 passes and LocalStack is running

## What Terraform does

Terraform is declarative: you describe what you want in `.tf` files, and Terraform figures out the API calls to make it so. Three files in this directory do the work:

| File | What it holds |
| --- | --- |
| `versions.tf` | Terraform and provider versions, plus the provider pointed at LocalStack |
| `main.tf` | The bucket and its versioning |
| `variables.tf` | The inputs, with a default bucket name |
| `outputs.tf` | The values Terraform prints when it finishes |

The provider block in `versions.tf` is the only LocalStack-specific part. Everything else — the resource, the variables, the outputs — is identical to what you would write against real AWS. That is the point of the whole series: the Terraform is real, the cloud is a mock.

## Steps

### 1. Initialise the directory

```bash
cd labs/01-first-apply
terraform init
```

`init` downloads the AWS provider plugin (hashicorp/aws, version 6.x) into `.terraform/` and locks its version in `.terraform.lock.hcl`. Nothing is created in the cloud yet — `init` only prepares your machine.

Example output (abridged):

```text
Initializing the backend...
Initializing provider plugins...
- Finding hashicorp/aws versions matching "~> 6.0"...
- Installing hashicorp/aws v6.74.0...
- Installed hashicorp/aws v6.74.0

Terraform has been successfully initialized!
```

### 2. Read the plan

```bash
terraform plan
```

Terraform compares your files against the state (there is none yet, so everything is new) and prints what it would do:

```text
Terraform will perform the following actions:

  # aws_s3_bucket.first will be created
  + resource "aws_s3_bucket" "first" {
      + bucket        = "soc-first-apply"
      + force_destroy = true
      + tags          = {
          + "Lab"       = "01-first-apply"
          + "ManagedBy" = "terraform"
          + "Name"      = "soc-first-apply"
        }
    }

  # aws_s3_bucket_versioning.first will be created
  ...

Plan: 2 to add, 0 to change, 0 to destroy.
```

Read the plan every time. The plan is the contract: if it says something you did not expect, stop and find out why before you apply.

### 3. Apply it

```bash
terraform apply
```

Terraform asks for confirmation — type `yes`. It calls the S3 API on LocalStack, creates the bucket, turns on versioning, and writes the results into `terraform.tfstate`.

Example output (abridged):

```text
aws_s3_bucket.first: Creating...
aws_s3_bucket.first: Creation complete after 0s
aws_s3_bucket_versioning.first: Creating...
aws_s3_bucket_versioning.first: Creation complete after 0s

Apply complete! Resources: 2 added, 0 changed, 0 destroyed.

Outputs:

bucket_arn = "arn:aws:s3:::soc-first-apply"
bucket_name = "soc-first-apply"
```

### 4. Prove the bucket exists — outside Terraform

Terraform saying so is not proof. Ask the API directly:

```bash
aws --endpoint-url http://localhost:4566 s3 ls
```

Example output:

```text
2026-11-30 20:00:00 soc-first-apply
```

The bucket is there, in the mock cloud, created by two API calls Terraform made on your behalf.

### 5. Read the state file

```bash
terraform state list
terraform show -json | python3 -m json.tool | head -60
```

`terraform.tfstate` is a JSON file in this directory. It records, for each resource, the real ID the cloud assigned and every attribute Terraform read back. Terraform uses it on the next plan to work out what changed — without it, Terraform would try to create the bucket again.

Two rules that matter for the rest of the series:

- **State is the source of truth for Terraform.** The `.tf` files say what you want; the state says what exists. When they disagree, the plan shows the difference.
- **Never hand-edit the state file.** Lab 06 shows you the safe ways to fix state when it goes wrong, and why editing the JSON by hand is how Friday afternoons get ruined.

### 6. Destroy it

```bash
terraform destroy
```

Type `yes`. Terraform deletes the bucket and the versioning, and empties the state file. Run `aws --endpoint-url http://localhost:4566 s3 ls` again — the bucket is gone.

Destroying is a skill, not an afterthought. Every lab ends with a destroy step, and the capstone ends with one too, because a lab that leaves resources behind teaches the wrong habit.

## Expected output

- `terraform plan` shows 2 to add, 0 to change, 0 to destroy
- `terraform apply` ends with `Apply complete!` and prints the bucket name and ARN
- `aws s3 ls` against LocalStack lists `soc-first-apply`
- `terraform state list` shows `aws_s3_bucket.first` and `aws_s3_bucket_versioning.first`
- `terraform destroy` removes the bucket

## Check your work

- [ ] You can explain what `init`, `plan`, `apply`, and `destroy` each do
- [ ] You read the plan before applying it
- [ ] You verified the bucket with the AWS CLI, not just with Terraform
- [ ] You opened `terraform.tfstate` and found the bucket's ARN in it
- [ ] The bucket is destroyed and the directory is clean
