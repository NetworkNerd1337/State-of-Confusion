# Capstone — Build it, break it, recover it

## Objective

Build a full environment from scratch with the series' modules — VPC, two S3 buckets, a DynamoDB table, an IAM role — on the remote backend from Lab 04. Then break the state on purpose, twice, and recover it both times. If you can do that calmly, you are ready to run Terraform for a team.

## What you will need

- Every lab before this one. The capstone adds no new resources except DynamoDB and IAM, and both are explained where they appear.

## Steps

### 1. Build the environment

The bootstrap from Lab 04 must exist first — the state bucket and lock table. If you destroyed them at the end of Lab 04, re-apply the bootstrap:

```bash
cd ../04-state/bootstrap
terraform init
terraform apply
cd ../../capstone
```

This directory already has a `backend.tf`, so initialise with migration and apply:

```bash
terraform init -migrate-state
terraform plan
terraform apply
```

The plan shows the VPC module's ten resources, two buckets with versioning, a DynamoDB table, an IAM role, and its policy — seventeen resources, one root, no new syntax.

Two new pieces worth reading before you apply:

- **`aws_dynamodb_table`** — pay-per-request, so there is no capacity to size and no bill to watch. The hash key is `id`, a string. That is the whole data model for this lab's fictional app.
- **`aws_iam_role` and `aws_iam_role_policy`** — the role can be assumed by EC2, and the policy lets it read the two buckets and nothing else. Least privilege, written down: `s3:GetObject` and `s3:ListBucket`, on exactly these two buckets. The policy is built with `jsonencode`, so Terraform checks the structure before the API ever sees it.

### 2. Verify it outside Terraform

```bash
./verify.sh
```

Example output:

```text
PASS  VPC exists
PASS  website bucket exists
PASS  assets bucket exists
PASS  DynamoDB table exists
PASS  IAM role exists
Capstone environment verified: VPC, two buckets, table, and role all exist.
```

`verify.sh` asks the AWS CLI, not Terraform, because Terraform reporting on its own work is not verification.

### 3. Break one: forget the table

Back the state up first — always:

```bash
terraform state pull > state-backup.json
```

Now remove the DynamoDB table from the state:

```bash
terraform state rm 'aws_dynamodb_table.app_data'
terraform plan
```

The plan proposes creating the table again. The table still exists — check with the AWS CLI — but Terraform has forgotten it. Recover it the way Lab 06 taught you:

```bash
terraform import 'aws_dynamodb_table.app_data' soc-dev-app-data
terraform plan
```

Empty plan. The table was never touched; only the record was removed and restored.

### 4. Break two: lose the whole state file

This one uses the versioning on the state bucket from Lab 04. Delete the local copy of nothing — the state lives in S3 now, so instead, simulate the disaster: delete the state object from the bucket.

```bash
aws --endpoint-url http://localhost:4566 s3api delete-object \
  --bucket soc-terraform-state --key soc/capstone/terraform.tfstate
terraform plan
```

Terraform reports no state file and proposes creating all seventeen resources again — while all seventeen already exist. This is the nightmare scenario, and the recovery is one command, because the bucket is versioned:

```bash
aws --endpoint-url http://localhost:4566 s3api list-object-versions \
  --bucket soc-terraform-state --prefix soc/capstone/terraform.tfstate \
  --query 'Versions[].[VersionId,IsLatest]' --output text
```

Take the `VersionId` where `IsLatest` is `false` — the version from before your delete — and restore it:

```bash
aws --endpoint-url http://localhost:4566 s3api get-object \
  --bucket soc-terraform-state --key soc/capstone/terraform.tfstate \
  --version-id <VERSION-ID> /tmp/restored.tfstate
aws --endpoint-url http://localhost:4566 s3api put-object \
  --bucket soc-terraform-state --key soc/capstone/terraform.tfstate \
  --body /tmp/restored.tfstate
terraform plan
```

Empty plan. The state is back, the environment never noticed, and the whole incident took two minutes — because the bucket had versioning on, which is exactly why Lab 04 turned it on.

### 5. Destroy everything, in order

```bash
terraform destroy
cd ../04-state/bootstrap
terraform destroy
cd ../..
```

Destroy the environment first, then the bootstrap. The order matters: the state bucket holds the capstone's state until the capstone is gone.

## Expected output

- `terraform plan` shows 17 to add
- `./verify.sh` reports five passes
- After `state rm`, the plan proposes recreating the table; after `import`, the plan is empty
- After deleting the state object, the plan proposes recreating everything; after restoring the previous version, the plan is empty
- Everything is destroyed, bootstrap included

## Check your work

- [ ] You can explain every resource in the capstone in one sentence each
- [ ] You verified the environment with the AWS CLI, not just Terraform
- [ ] You recovered the table from a `state rm` with an import
- [ ] You recovered the whole state file from bucket versioning
- [ ] You can say why the state bucket has versioning on
- [ ] Everything is destroyed, including the bootstrap
