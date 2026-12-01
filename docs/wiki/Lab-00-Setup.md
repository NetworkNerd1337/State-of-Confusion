# Lab 00 — Setup

Install the toolchain and prove your machine is ready: Terraform, Docker, the AWS CLI, Git, and a free LocalStack account.

> **Purpose:** never debug a lab before you have proven the tools work.

| Time | Level | You need first |
| --- | --- | --- |
| About 30 minutes | Novice | Nothing |

## What you install, and why

| Tool | What it does here |
| --- | --- |
| Terraform 1.17.2 | Reads your `.tf` files and drives the AWS provider |
| Docker Engine 24+ | Runs LocalStack — the whole mock cloud is one container |
| LocalStack | Emulates the AWS APIs on `http://localhost:4566` |
| AWS CLI v2 | Talks to LocalStack exactly like it talks to real AWS |
| Git | Cloning the repo, branching in later labs |

Terraform is the only tool that is new to most learners. The rest you may already have; the check script tells you what is missing instead of making you guess.

## The two steps people skip

**The LocalStack account.** Since March 2026, LocalStack requires an account to run — even the free plan. Create one at [localstack.cloud](https://localstack.cloud) (no card, no billing) and export the auth token. Without it, the container starts and then refuses to serve anything, which looks like a Docker problem and is not.

**The fake credentials.** Every command in the series uses `test` / `test` as the AWS credentials and account `000000000000`. Those only work because the endpoint is your laptop. If `aws sts get-caller-identity` ever shows a real 12-digit account, stop — you are pointed at real AWS.

## The check script

`check-env.sh` in the lab directory runs ten checks: Terraform version, Docker CLI and daemon, AWS CLI v2, Git, the auth token, the LocalStack image, LocalStack answering on `:4566`, the AWS CLI reaching it, and Python 3.11+ for Checkov in Lab 05. Fix anything it reports as FAIL and run it again until all ten pass.

The full steps, with the install commands and the expected output, are in the [lab README](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/labs/00-setup/README.md).

## Gotchas

- **Docker permission errors on Linux** mean your user is not in the `docker` group. Add yourself and log back in; do not run Docker as root for these labs.
- **"LocalStack starts but nothing answers"** usually means the auth token is missing or wrong. Check `docker logs localstack` first.
- **Terraform version drift:** the labs pin 1.17.2. Older 1.x releases work for most labs, but the `moved` block behaviour and `terraform test` output in later labs assume 1.17.

**Next:** [Lab 01 — First Apply](Lab-01-First-Apply)
