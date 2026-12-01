# Lab 04 — State

Move Terraform state out of a file on your laptop and into S3, with DynamoDB locking so two people cannot apply at the same time. Then use workspaces to build a second environment from the same directory.

> **Purpose:** state is a team sport; learn the shared version before you need it.

| Time | Level | You need first |
| --- | --- | --- |
| 1 hour | Intermediate | [Lab 03 — Networking](Lab-03-Networking) |

## Why local state breaks

One person, one machine: local state works. The moment a second person or a second machine appears, it fails three ways: a teammate cannot see your state and tries to create a second copy of everything; two applies at once overwrite each other's state; and if the laptop dies, the state dies with it while the resources keep running, unmanaged.

Remote state fixes all three: one copy, in S3, locked by DynamoDB while anyone writes to it, versioned so a bad write can be undone.

## The migration

The lab does it in the safe order: build the network with local state, bootstrap the bucket and lock table with their own tiny root, add the backend block, then `terraform init -migrate-state`. Nothing in the cloud changes — the same resources, now tracked from S3. The state bucket has versioning on, which is the cheapest disaster recovery in the series and the reason the capstone's second break is recoverable.

## Locking, and the stuck lock

While anyone holds the lock, a second writer is refused instead of clobbering the first. If an apply is killed mid-flight, the lock stays behind and every later command refuses to run until it is cleared with `terraform force-unlock` — and only for a lock you know is stale. Never force-unlock a lock held by an apply that is still running.

## Workspaces vs. separate roots

Workspaces build a second environment from the same directory: the workspace name becomes part of the state key and part of the resource names. They are the simple answer to "dev and prod", and they are fine until the environments stop being identical — then separate roots per environment, which the capstone uses, are the answer.

The full steps, with the backend block and the locking demo, are in the [lab README](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/labs/04-state/README.md).

**Next:** [Lab 05 — Testing and Safety](Lab-05-Testing-and-Safety)
