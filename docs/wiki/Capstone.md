# Capstone

Build a full environment from scratch with the series' modules — VPC, two S3 buckets, a DynamoDB table, an IAM role — on the remote backend from Lab 04. Then break the state on purpose, twice, and recover it both times.

> **Purpose:** if you can do this calmly, you are ready to run Terraform for a team.

| Time | Level | You need first |
| --- | --- | --- |
| 1–2 hours | Intermediate | [Lab 06 — Teams and Scale](Lab-06-Teams-and-Scale) |

## The environment

Seventeen resources, one root, no new syntax: the VPC module's ten, two buckets with versioning, a DynamoDB table, an IAM role, and its policy. The only new pieces are DynamoDB (pay-per-request, hash key `id`) and IAM (a role EC2 can assume, with a policy that reads exactly the two buckets and nothing else — least privilege, written down).

Verify it outside Terraform with `./verify.sh`, which asks the AWS CLI — not Terraform — whether the VPC, both buckets, the table, and the role exist.

## Break one: forget the table

Remove the DynamoDB table from the state with `state rm`. The plan proposes creating it again, while the table still exists. Recover it with `import`. The table was never touched; only the record was removed and restored.

## Break two: lose the whole state file

Delete the state object from the bucket. Terraform proposes creating all seventeen resources again, while all seventeen already exist. Recover it from the bucket's previous version — which is why Lab 04 turned versioning on. The whole incident takes two minutes, because the recovery was set up before the disaster.

## The order that matters

Destroy the environment first, then the bootstrap. If you destroy the bucket while state still lives in it, the state file goes with it — and Terraform forgets the environment exists while the environment keeps running.

The full steps, with both recoveries spelled out, are in the [lab README](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/labs/capstone/README.md).

**Next:** [Roadmap](Roadmap)
