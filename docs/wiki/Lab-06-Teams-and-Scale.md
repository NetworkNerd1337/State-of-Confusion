# Lab 06 — Teams and Scale

Learn the three skills that separate a solo Terraform user from a team: versioning modules so a change cannot silently break every caller, renaming resources without destroying them, and repairing state when it breaks — on purpose, in a lab, before it happens on a Friday.

> **Purpose:** practise the recovery while it is still a drill.

| Time | Level | You need first |
| --- | --- | --- |
| 1 hour | Intermediate | [Lab 05 — Testing and Safety](Lab-05-Testing-and-Safety) |

## Renames destroy data — unless you say otherwise

Rename a module in code and Terraform reads it as "delete one bucket, create a different one", because the name in the code is the identity of the resource. A `moved` block tells Terraform the truth: same resource, new address. The plan goes from destroy-and-create to empty, nothing is touched, and the block is deleted once the state knows the new address.

## Pin modules to tags, never branches

A relative module path means every caller gets the module as it is right now, on this branch. Change it and every caller changes with it. A git source with `?ref=v1.2.0` pins the version; a breaking change ships as a major version and callers upgrade on their own schedule instead of all at once, at 4pm, by accident.

## State surgery, in order

The drill: back the state up first (`terraform state pull > state-backup.json`), remove a resource from the state with `state rm`, watch the plan propose recreating something that still exists, and recover it with `import`. The cloud is the truth, the state is a record of the truth, and `import` re-links them.

The recovery checklist, in full, is in the lab README — but the first three steps are the ones that matter most: stop, back up, read. Everything after that is mechanics.

The full steps, with the rename exercise and the surgery drill, are in the [lab README](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/labs/06-teams-and-scale/README.md).

**Next:** [Capstone](Capstone)
