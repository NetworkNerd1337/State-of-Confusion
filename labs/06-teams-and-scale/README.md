# Lab 06 — Teams and Scale

## Objective

Learn the three skills that separate a solo Terraform user from a team: versioning modules so a change cannot silently break every caller, renaming resources without destroying them, and repairing state when it breaks — on purpose, in a lab, before it happens on a Friday.

## What you will learn

- Module versioning: pinning a module to a git tag, and what a breaking change costs
- `moved` blocks: renaming a resource in code without destroying it in the cloud
- State surgery: `state rm`, `import`, `state pull` and `state push`, and the backup habit that makes all of it safe
- The recovery checklist for the day the state file ruins your afternoon

## Prerequisites

- Lab 04 done: remote state, locking, and workspaces
- Lab 05 done: tests and imports

## Steps

### 1. Apply the lab, then rename the bucket module

```bash
cd labs/06-teams-and-scale
terraform init
terraform apply
```

Now rename the module in `main.tf`: change `module "data_bucket"` to `module "app_bucket"`. Run `terraform plan` and read it before you touch anything:

```text
  # module.app_bucket.aws_s3_bucket.this will be created
  # module.data_bucket.aws_s3_bucket.this will be destroyed
  # module.data_bucket.aws_s3_bucket_versioning.this will be destroyed
  # module.app_bucket.aws_s3_bucket_versioning.this will be created

Plan: 2 to add, 0 to change, 2 to destroy.
```

Terraform thinks you deleted one bucket and created a different one, because as far as it knows, the name in the code is the identity of the resource. Renaming code renamed the resource. Do not apply this plan — it would delete the bucket and its contents.

Add a `moved` block to `main.tf` telling Terraform the truth:

```hcl
moved {
  from = module.data_bucket
  to   = module.app_bucket
}
```

Run `terraform plan` again:

```text
  # module.data_bucket.aws_s3_bucket.this has moved to module.app_bucket.aws_s3_bucket.this
  # module.data_bucket.aws_s3_bucket_versioning.this has moved to module.app_bucket.aws_s3_bucket_versioning.this

Plan: 0 to add, 0 to change, 0 to destroy.
```

The move is recorded in the state, nothing is created or destroyed, and the rename is done. Apply it to record the move, then delete the `moved` block — once the state knows the new address, the block has done its job and keeping it is clutter. (Terraform 1.17 also offers `terraform state mv` for the same job; the block is better because it is reviewed in code, like everything else.)

Revert the rename afterwards, or keep it — either way, the plan is empty and the bucket survived.

### 2. Version a module with a git source

So far every module call has used a relative path: `source = "../../modules/vpc"`. That means every caller gets the module as it is right now, on this branch, at this commit. Change the module and every caller changes with it — including the ones you forgot about.

Real teams pin modules to versions. The module lives in a git repository, and the caller names a tag:

```hcl
module "network" {
  source = "github.com/NetworkNerd1337/State-of-Confusion//modules/vpc?ref=v1.2.0"
  # ...same inputs...
}
```

The `?ref=` is the version. `v1.2.0` is a tag; `main` is a branch and moves under you, so never pin a branch in production. A breaking change — a renamed output, a removed variable — ships as a major version, and callers upgrade on their own schedule instead of all at once, at 4pm, by accident.

Try it: create a file `versioned.tf` in this directory with the block above, run `terraform init`, and watch Terraform clone the module from GitHub. Then delete `versioned.tf` — the exercise is the point, not the file.

### 3. State surgery: break it, then fix it

This is the drill the whole lab is named after. Work in this lab's directory, with the lab applied and healthy.

First, the habit that makes everything else safe: back the state up.

```bash
terraform state pull > state-backup.json
```

That file is your way back. If the next three steps go wrong, `terraform state push state-backup.json` restores it — but only if you made the backup before you started breaking things.

Now break it. Remove the bucket from the state (not from the cloud — from Terraform's memory of the cloud):

```bash
terraform state rm 'module.data_bucket.aws_s3_bucket.this'
terraform plan
```

The plan now proposes creating the bucket again, because Terraform no longer knows it exists. The bucket is still there — check with the AWS CLI — but Terraform has forgotten it. This is exactly the state a teammate causes by running `state rm` carelessly, or a crashed apply leaves behind.

Recover it with an import:

```bash
terraform import 'module.data_bucket.aws_s3_bucket.this' soc-dev-lab06-data
terraform plan
```

The plan is empty again. The resource was never touched; only the record of it was removed and restored. That is the whole of state surgery: the cloud is the truth, the state is a record of the truth, and `import` re-links them.

### 4. The recovery checklist

Print this and keep it near your terminal. It is the whole lab on one card:

1. **Stop.** Do not run `apply` until you understand what the state thinks happened.
2. **Back up.** `terraform state pull > state-backup-$(date +%Y%m%d-%H%M%S).json`.
3. **Read.** `terraform state list` and `terraform show` — what does Terraform think exists?
4. **Compare.** Check the cloud directly (AWS CLI, console) — what actually exists?
5. **Repair with the smallest tool:** `moved` for renames, `import` for forgotten resources, `state rm` for resources that should never have been tracked, `force-unlock` only for a lock you know is stale.
6. **Plan until empty.** The plan is empty when the record matches reality again.
7. **Never hand-edit the state JSON.** The one time it works is the time it teaches you to do it again, and the second time it corrupts the file.

### 5. Destroy

```bash
terraform destroy
```

## Expected output

- Renaming the module without a `moved` block proposes destroy and create; with the block, the plan is empty
- A git-sourced module initialises from the repository at the pinned ref
- `terraform state rm` makes the plan propose recreating a bucket that still exists
- `terraform import` restores it and the plan goes empty
- `terraform destroy` removes the lab

## Check your work

- [ ] You can explain why a rename without a `moved` block destroys data
- [ ] You can say why modules are pinned to tags, never to branches
- [ ] You made a state backup before surgery, and you can say how to restore it
- [ ] You broke the state and recovered it with `import`
- [ ] You can recite the recovery checklist's first three steps without looking
- [ ] The lab is destroyed
