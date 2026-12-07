# State of Confusion

Terraform and infrastructure as code, against a mock cloud that can't send you a bill.

You declare a whole mock cloud in Terraform against LocalStack: networks, storage, a database and identity. Then you review it in a pipeline, break the state file on purpose, and recover it. No cloud bill, ever. It's written for novice to intermediate folks, and it costs $0.

## The series

This is one of six labs in the Cloud Ops Series. Same formula every time: one thing, built up lab by lab, on your laptop, for $0. Pick any of them, start at Lab 00, and go in order inside that repo. You don't need to have done the others first.

- [Breaking Prod](https://github.com/NetworkNerd1337/Breaking-Prod): network automation with Python, Netmiko and Ansible
- [Deploy on Friday](https://github.com/NetworkNerd1337/Deploy-on-Friday): CI/CD, shipping a Flask app through a real pipeline
- **State of Confusion** (this repo): Terraform and infrastructure as code, against LocalStack
- [Hallucination Station](https://github.com/NetworkNerd1337/Hallucination-Station): LLM apps on local models (RAG, evals, prompt injection)
- [Assume Breach](https://github.com/NetworkNerd1337/Assume-Breach): blue-team detection with Wazuh, Atomic Red Team and Sigma
- [CrashLoopBackOff](https://github.com/NetworkNerd1337/CrashLoopBackOff): Kubernetes, broken on purpose

More series live on the [Learning Labs](https://ryanthomashuff.com/learning-labs/) page.

## Who this is for

- Anyone who configures cloud resources by clicking and wants to stop.
- Network engineers who know subnets and routing and want to declare them as code instead of typing them into a console.
- Anyone curious about DevOps who would rather learn infrastructure as code by building a real cloud than by reading about it.

You do not need a cloud account, a server, or any hardware. You need a laptop and a free LocalStack account.

## How it fits together

There is one reference cloud, and every lab after Lab 01 builds it:

- **A mock AWS cloud on your laptop**: LocalStack emulates the AWS APIs (S3, DynamoDB, IAM, VPC, EC2) on `http://localhost:4566`. You use the real AWS provider and the real AWS APIs. Nothing is billed, nothing leaves your machine.
- **One network, declared in code**: a VPC at `10.20.0.0/16`, two availability zones, public and private subnets, a security group. The addressing is ordinary CIDR math, written in HCL instead of click-ops.

The labs follow one spine; the same cloud, progressively built as code:

| Lab | What you do | What you learn |
| --- | ----------- | -------------- |
| [00: Setup](labs/00-setup/README.md) | Install Terraform, Docker, LocalStack; verify your machine | The toolchain, and how to prove it works |
| [01: First Apply](labs/01-first-apply/README.md) | Create an S3 bucket; read the state file | Resources, plan/apply/destroy, state |
| [02: Variables & Modules](labs/02-variables-and-modules/README.md) | Variables, outputs, locals, your first module | Reuse, inputs and outputs |
| [03: Networking](labs/03-networking/README.md) | VPC, subnets, security groups as code | The network, declared |
| [04: State](labs/04-state/README.md) | Remote state in S3, locking, workspaces | Shared state, safe teams |
| [05: Testing & Safety](labs/05-testing-and-safety/README.md) | Tests, policy checks, drift, import | Proving it works before it ships |
| [06: Teams & Scale](labs/06-teams-and-scale/README.md) | Module versions, moved blocks, state surgery | Growing up without breaking down |
| [Capstone](labs/capstone/README.md) | Build a full environment, break the state, recover it | Everything, end to end |

Each lab is self-contained: its own README, its own files, and a closing check so you know when you are done.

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

Everything here is free. LocalStack's free Hobby plan covers every service these labs use. S3, DynamoDB, IAM, and the EC2 networking APIs (VPC, subnets, security groups). Terraform is free software. There is no cloud bill, no license server, no trial that expires. The reading and the exercises are free and always will be.

One limit up front: on the free plan, EC2 instances are **mocked**; the API answers, but no real machine runs behind it. These labs never need a real instance. If you want real EC2 locally, that needs LocalStack's paid Base plan, or a real AWS account.

## How to start

```bash
git clone https://github.com/NetworkNerd1337/State-of-Confusion.git
cd State-of-Confusion
```

Then open [Lab 00: Setup](labs/00-setup/README.md) and go in order. The labs build on each other; skipping ahead works, but you will miss the part where the pieces connect.

## Free, and not for sale

This project exists because the knowledge to run a cloud should not be locked behind a paywall or a certification. Nothing here is sold. If it helps you, the best way to pay it back is to share it with someone who needs it, or to open an issue when something is wrong, see [CONTRIBUTING.md](CONTRIBUTING.md).

## Answers

**Spoiler warning.** This repo has no answer key, so there is no file to avoid. Each lab folder holds the working Terraform you apply, and `labs/capstone/verify.sh` checks the result with the AWS CLI and reports pass or fail rather than the fix.

Reading ahead in a lab's README can still give away its steps, so work through the labs in order.

Try each lab on your own first. Using these when you are truly stuck is fine.

## Contributing

Found a mistake, a command that failed, or a confusing explanation? Open an issue; that is how the labs get better. See [CONTRIBUTING.md](CONTRIBUTING.md) for how. Never paste credentials, tokens, or real IP addresses or hostnames into an issue.

## License

Apache License 2.0, see [LICENSE](LICENSE).

Copyright 2026 Ryan Thomas Huff.
