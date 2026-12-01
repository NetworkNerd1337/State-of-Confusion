# Lab 02 — Variables and Modules

## Objective

Turn Lab 01's hand-built bucket into a reusable module, then call it twice — one bucket for data, one for logs — with different inputs. Learn variables, outputs, locals, and `.tfvars` files along the way.

## What you will learn

- The four variable types you will actually use: string, bool, map, list
- Input validation: rejecting a bad value before Terraform touches the cloud
- `locals`: values computed once and shared everywhere
- Modules: a directory of `.tf` files with inputs and outputs, called like a function
- `.tfvars` files: values that live outside the code

## Prerequisites

- Lab 01 done: you have applied and destroyed a bucket, and you know what state is

## Why modules

Lab 01's bucket was 20 lines. A real environment has dozens of buckets, and nobody copies those 20 lines dozens of times — copies drift, and drift is how a bucket in prod ends up without versioning while the one in dev has it.

A module is the same 20 lines, written once, in a directory with declared inputs (`variables.tf`) and declared outputs (`outputs.tf`). The root calls it with different inputs and gets different buckets. The module lives in `modules/s3-bucket/` at the repository root — it is the same bucket Lab 01 built, with the hardcoded name replaced by a `bucket_name` variable.

## Steps

### 1. Read the module

Open `modules/s3-bucket/main.tf`. It is Lab 01's `main.tf` with three changes:

- `bucket_name`, `versioning`, `force_destroy`, and `tags` are variables instead of hardcoded values.
- The tags are merged with `merge()`, so the module always adds `ManagedBy = "terraform"` and the caller adds the rest.
- It exposes two outputs: `bucket_name` and `bucket_arn`.

The module has no provider block and no `terraform` block. Modules inherit the provider configuration from the root that calls them — that is why every lab root carries its own `versions.tf`.

### 2. Read this lab's root

Open `main.tf` in this directory. Two `module` blocks call the same module:

```hcl
module "data_bucket" {
  source = "../../modules/s3-bucket"

  bucket_name = "soc-${var.environment}-data"
  versioning  = true
  tags        = local.common_tags
}

module "logs_bucket" {
  source = "../../modules/s3-bucket"

  bucket_name = "soc-${var.environment}-logs"
  versioning  = false
  tags        = local.common_tags
}
```

The data bucket gets versioning; the logs bucket does not — logs are write-once and versioning them would double the storage for no benefit. Same module, different inputs, different buckets. The `locals` block holds the tags both buckets share, so changing a tag means editing one place.

### 3. Apply with the default values

```bash
cd labs/02-variables-and-modules
terraform init
terraform plan
terraform apply
```

The plan shows two buckets plus two versioning resources — four resources from about fifteen lines of root code. The outputs print both bucket names.

### 4. Change a value without touching the code

Variables are inputs, and inputs can come from outside the `.tf` files. This directory ships a `terraform.tfvars` file that sets `environment = "dev"` and adds an `Owner` tag. Override it on the command line instead:

```bash
terraform plan -var='environment=staging'
```

The plan now wants to replace both buckets — the names contain the environment, so changing it renames them. That is correct behaviour, and it is also a lesson: **names that come from variables make renaming cheap to cause and expensive to notice**. Do not apply this plan. Press `n` at the confirmation, or run `terraform plan -destroy` thinking first — renaming a bucket destroys the old one and its contents.

Then try the validation block. It only allows `dev`, `staging`, or `prod`:

```bash
terraform plan -var='environment=banana'
```

Example output:

```text
Error: Invalid value for variable

  on variables.tf line 1:
   1: variable "environment" {

Environment must be dev, staging, or prod.
```

Terraform rejected the value before it talked to the cloud. That is what validation is for: fail fast, fail in your terminal, not halfway through an apply.

### 5. Destroy

```bash
terraform destroy
```

## Expected output

- `terraform plan` shows 4 to add: two buckets, two versioning resources
- The outputs list `soc-dev-data` and `soc-dev-logs`
- `terraform plan -var='environment=staging'` proposes replacing both buckets (do not apply it)
- `terraform plan -var='environment=banana'` fails validation before any plan
- `terraform destroy` removes both buckets

## Check your work

- [ ] You can explain the difference between a variable, a local, and an output
- [ ] You can say why the module has no provider block
- [ ] You changed a value with `-var` and saw the plan change
- [ ] You saw the validation block reject a bad environment name
- [ ] Both buckets are destroyed
