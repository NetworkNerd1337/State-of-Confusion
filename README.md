# State of Confusion

Learn Terraform and infrastructure as code by building a whole cloud on your laptop — and surviving the state file.

State of Confusion is a set of hands-on labs for **novice to intermediate** learners. You take one small mock cloud and build it as code — piece by piece, lab by lab — until a full environment (network, storage, database, identity) is declared in Terraform, tested, reviewed in a pipeline, and recoverable when the state breaks. Every lab runs against real tools. Nothing here is simulated, and nothing here costs money.

Part of the Breaking Prod lab venture. Each series stands alone — pick
any one, in any order. [Breaking Prod](https://github.com/NetworkNerd1337/Breaking-Prod)
automated a network and [Deploy on Friday](https://github.com/NetworkNerd1337/Deploy-on-Friday)
automated shipping; this one automates the cloud the app ships into.
They share the same formula — one thing, progressively delivered, on
your laptop — and the same audience.

## Who this is for

- Anyone who configures cloud resources by clicking and wants to stop.
- Network engineers who know subnets and routing and want to declare them as code instead of typing them into a console.
- Anyone curious about DevOps who would rather learn infrastructure as code by building a real cloud than by reading about it.

You do not need a cloud account, a server, or any hardware. You need a laptop and a free LocalStack account.

## How it fits together

There is one reference cloud, and every lab after Lab 01 builds it:

- **A mock AWS cloud on your laptop** — LocalStack emulates the AWS APIs (S3, DynamoDB, IAM, VPC, EC2) on `http://localhost:4566`. You use the real AWS provider and the real AWS APIs. Nothing is billed, nothing leaves your machine.
- **One network, declared in code** — a VPC at `10.20.0.0/16`, two availability zones, public and private subnets, a security group. If you did Breaking Prod, the addressing will look familiar: same CIDR math, now written in HCL instead of router configs.

The labs follow one spine — the same cloud, progressively built as code:

| Lab | What you do | What you learn |
| --- | ----------- | -------------- |
| [00 — Setup](labs/00-setup/README.md) | Install Terraform, Docker, LocalStack; verify your machine | The toolchain, and how to prove it works |
| [01 — First Apply](labs/01-first-apply/README.md) | Create an S3 bucket; read the state file | Resources, plan/apply/destroy, state |
| [02 — Variables & Modules](labs/02-variables-and-modules/README.md) | Variables, outputs, locals, your first module | Reuse, inputs and outputs |
| [03 — Networking](labs/03-networking/README.md) | VPC, subnets, security groups as code | The network, declared |
| [04 — State](labs/04-state/README.md) | Remote state in S3, locking, workspaces | Shared state, safe teams |
| [05 — Testing & Safety](labs/05-testing-and-safety/README.md) | Tests, policy checks, drift, import | Proving it works before it ships |
| [06 — Teams & Scale](labs/06-teams-and-scale/README.md) | Module versions, moved blocks, state surgery | Growing up without breaking down |
| [Capstone](labs/capstone/README.md) | Build a full environment, break the state, recover it | Everything, end to end |

Each lab is self-contained: its own README, its own files, and a "Check your work" section so you know when you are done.

## Prerequisites

| Tool | Version | Notes |
| --- | --- | --- |
| Linux (or WSL2 on Windows) | Ubuntu 22.04+ / Debian 12+ recommended | LocalStack runs in Docker; macOS needs Docker Desktop |
| Docker Engine | 24+ | `docker run hello-world` must work |
| Terraform | 1.17.2 | `terraform version`; install from releases.hashicorp.com |
| AWS CLI | v2 | `aws --version`; used with `--endpoint-url http://localhost:4566` |
| LocalStack account | free | For the auth token; no card, no billing |
| Git | any recent | For cloning and branching |

Lab 00 walks through all of this and includes a script that checks each item and tells you what is missing.

## Cost: $0

Everything here is free. LocalStack's free Hobby plan covers every service these labs use — S3, DynamoDB, IAM, and the EC2 networking APIs (VPC, subnets, security groups). Terraform is free software. There is no cloud bill, no license server, no trial that expires. The reading and the exercises are free and always will be.

One honest limit, up front: on the free plan, EC2 instances are **mocked** — the API answers, but no real machine runs behind it. These labs never need a real instance. If you want real EC2 locally, that needs LocalStack's paid Base plan — or a real AWS account.

## How to start

```bash
git clone https://github.com/NetworkNerd1337/State-of-Confusion.git
cd State-of-Confusion
```

Then open [Lab 00 — Setup](labs/00-setup/README.md) and go in order. The labs build on each other; skipping ahead works, but you will miss the part where the pieces connect.

## Free, and not for sale

This project exists because the knowledge to run a cloud should not be locked behind a paywall or a certification. Nothing here is sold. If it helps you, the best way to pay it back is to share it with someone who needs it, or to open an issue when something is wrong — see [CONTRIBUTING.md](CONTRIBUTING.md).

## Contributing

Found a mistake, a command that failed, or a confusing explanation? Open an issue — that is how the labs get better. See [CONTRIBUTING.md](CONTRIBUTING.md) for how. Never paste credentials, tokens, or real IP addresses or hostnames into an issue.

## License

Apache License 2.0 — see [LICENSE](LICENSE).

Copyright 2026 Ryan Thomas Huff.
