# Lab 04 — State

## Objective

Move Terraform state out of a file on your laptop and into S3, with DynamoDB locking so two people cannot apply at the same time. Then use workspaces to build a second environment from the same directory.

## What you will learn

- Why local state breaks the moment a second person (or a second machine) appears
- How the S3 backend and DynamoDB locking work together
- How to migrate state without destroying anything
- Workspaces: one directory, two environments, two state files
- What a stuck lock looks like and how to recover from it safely

## Prerequisites

- Lab 03 done: you can build the VPC module and explain what state is

## The problem with local state

So far, `terraform.tfstate` has lived in the lab directory. That works for one person on one machine, and it fails everywhere else:

- A teammate cannot see your state, so their Terraform thinks nothing exists and tries to create a second copy of everything.
- Two applies at once overwrite each other's state, and the loser deletes resources the winner created.
- If the laptop dies, the state dies with it, and Terraform forgets the cloud exists — the resources keep running, unmanaged, and the next apply tries to build duplicates.

Remote state fixes all three: one copy, in S3, locked by DynamoDB while anyone is writing to it, versioned so a bad write can be undone.

## Steps

### 1. Build the network with local state first

```bash
cd labs/04-state
terraform init
terraform apply
```

This is the same VPC as Lab 03. The state file is local, in this directory. You are about to move it.

### 2. Bootstrap the state bucket and lock table

Remote state needs a home before anything can move in, so the bucket and table are created by a tiny root with its own local state:

```bash
cd bootstrap
terraform init
terraform apply
cd ..
```

That creates `soc-terraform-state` (versioning on, so a corrupted state file can be rolled back to the previous version) and `soc-terraform-locks` (a DynamoDB table with one hash key, `LockID`).

### 3. Add the backend and migrate

Create a file named `backend.tf` in this directory with this block:

```hcl
terraform {
  backend "s3" {
    bucket                      = "soc-terraform-state"
    key                         = "soc/lab04/terraform.tfstate"
    region                      = "us-east-1"
    dynamodb_table              = "soc-terraform-locks"
    encrypt                     = true
    use_path_style              = true
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true

    endpoints {
      s3       = "http://localhost:4566"
      dynamodb = "http://localhost:4566"
    }
  }
}
```

Then migrate:

```bash
terraform init -migrate-state
```

Terraform asks whether to copy the existing state to the new backend. Answer `yes`. It uploads `terraform.tfstate` into the bucket under `soc/lab04/terraform.tfstate` and deletes the local copy. Nothing in the cloud changes — the same nine resources, now tracked from S3.

### 4. Prove the state lives in S3

```bash
aws --endpoint-url http://localhost:4566 s3 ls s3://soc-terraform-state/soc/lab04/
aws --endpoint-url http://localhost:4566 s3api get-object \
  --bucket soc-terraform-state --key soc/lab04/terraform.tfstate /tmp/state.json
python3 -c "import json; d = json.load(open('/tmp/state.json')); print('resources:', len(d['resources']))"
```

Example output:

```text
2026-11-30 20:00:00        847 soc/lab04/terraform.tfstate
resources: 7
```

Seven entries, not ten: resources built with `for_each` collapse into one entry each in the state file (the two public subnets are one entry with two instances, and so on). The exact count matters less than the fact that the file is there, in the bucket, versioned.

### 5. Watch the lock work

Start an apply in one terminal, and while it is running, run a plan in a second terminal:

```bash
# terminal 1
terraform apply -replace="module.network.aws_vpc.this"

# terminal 2, at the same time
terraform plan
```

The second command prints something like:

```text
Acquiring state lock. This may take a few moments...
Error acquiring the state lock

Error message: ConditionalCheckFailedException: The conditional request failed
```

That is the lock doing its job: DynamoDB holds one lock item per state file, and the second writer waits instead of clobbering the first. If the apply in terminal 1 finishes before you run the plan, run it again with `-replace` — the point is to see the lock, not to race it perfectly.

### 6. Recover a stuck lock (safely)

Kill an apply mid-flight some day and the lock stays behind. Terraform will refuse every later command until it is cleared. The recovery is one command:

```bash
terraform force-unlock <LOCK-ID>
```

Terraform prints the lock ID in the error. Two rules, both load-bearing:

- **Only force-unlock a lock you know is stale** — a killed process, a crashed laptop. Never force-unlock a lock held by an apply that is still running; two writers to one state file is how resources get deleted twice.
- **Say the lock ID out loud first.** If the ID does not match the one in your error, stop.

### 7. Workspaces: a second environment from the same directory

```bash
terraform workspace new prod
terraform workspace list
terraform apply
```

The workspace name becomes part of the state key (`env:/prod/soc/lab04/terraform.tfstate`) and part of the resource names (`soc-prod-vpc`). Same directory, same code, a second network. Switch back with `terraform workspace select default`.

Workspaces are the simple answer to "dev and prod". The fuller answer — separate roots per environment, which Lab 06 and the capstone use — comes later. Workspaces are fine until the environments stop being identical, and then they are not.

### 8. Destroy (both workspaces)

```bash
terraform workspace select prod
terraform destroy
terraform workspace select default
terraform destroy
cd bootstrap
terraform destroy
cd ..
```

Destroy the workspaces first, then the bootstrap resources. If you destroy the bucket while state still lives in it, the state file goes with it — and then Terraform forgets the network exists while the network keeps running.

## Expected output

- `terraform init -migrate-state` copies the state into `s3://soc-terraform-state/soc/lab04/terraform.tfstate`
- The local `terraform.tfstate` is gone after migration
- `aws s3 ls` shows the state object in the bucket
- A second concurrent write is refused by the lock
- The `prod` workspace builds a second VPC named `soc-prod-vpc`
- Both workspaces and the bootstrap resources are destroyed at the end

## Check your work

- [ ] You can explain why local state fails for teams
- [ ] You migrated state without destroying anything
- [ ] You saw the state object in S3 and counted its resources
- [ ] You saw the lock refuse a second writer
- [ ] You can say when to use `force-unlock` and when never to
- [ ] You built and destroyed both workspaces, then the bootstrap
