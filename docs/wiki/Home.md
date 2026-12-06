# State of Confusion

Learn Terraform and infrastructure as code by building a whole cloud on your laptop — and surviving the state file.

State of Confusion is a set of hands-on labs for **novice to intermediate** learners. You take one small mock cloud and build it as code — piece by piece, lab by lab — until a full environment is declared in Terraform, tested, reviewed in a pipeline, and recoverable when the state breaks. Every lab runs against real tools. Nothing here is simulated, and nothing here costs money.

Part of the Breaking Prod lab venture. Each series stands alone — pick any one, in any order. [Breaking Prod](https://github.com/NetworkNerd1337/Breaking-Prod) automated a network and [Deploy on Friday](https://github.com/NetworkNerd1337/Deploy-on-Friday) automated shipping; this one automates the cloud the app ships into.

[![Labs](https://img.shields.io/badge/labs-8-brightgreen?style=flat)](Contents) [![Cost](https://img.shields.io/badge/cost-%240-brightgreen?style=flat)](Contents) [![License](https://img.shields.io/badge/license-Apache--2.0-blue?style=flat)](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/LICENSE) [![CI](https://img.shields.io/github/actions/workflow/status/NetworkNerd1337/State-of-Confusion/ci.yml?branch=main&label=CI&style=flat)](https://github.com/NetworkNerd1337/State-of-Confusion/actions)

## Who this is for

- Anyone who configures cloud resources by clicking and wants to stop.
- Network engineers who know subnets and routing and want to declare them as code instead of typing them into a console.
- Anyone curious about DevOps who would rather learn infrastructure as code by building a real cloud than by reading about it.

You do not need a cloud account, a server, or any hardware. You need a laptop and a free LocalStack account.

## Pick a path

| If you are… | Start here |
| --- | --- |
| New to Terraform entirely | [Lab 00 — Setup](Lab-00-Setup) (do it first, then [Lab 01 — First Apply](Lab-01-First-Apply)) |
| A network engineer who knows subnets | [Lab 03 — Networking](Lab-03-Networking), then [Lab 04 — State](Lab-04-State) |
| Want to understand the cloud before touching anything | [The Reference Cloud](The-Reference-Cloud) |
| Building your own copy of the labs | [Lab 00 — Setup](Lab-00-Setup) |
| Looking something up | [Glossary](Glossary) or [Troubleshooting](Troubleshooting) |
| Want the whole journey in order | [Reading Order](Reading-Order) |

## The labs

One cloud, progressively built as code. Every lab after Lab 01 builds the same reference cloud.

| Lab | What you do | What you learn |
| --- | ----------- | -------------- |
| [00 — Setup](Lab-00-Setup) | Install Terraform, Docker, LocalStack; verify your machine | The toolchain, and how to prove it works |
| [01 — First Apply](Lab-01-First-Apply) | Create an S3 bucket; read the state file | Resources, plan/apply/destroy, state |
| [02 — Variables & Modules](Lab-02-Variables-and-Modules) | Variables, outputs, locals, your first module | Reuse, inputs and outputs |
| [03 — Networking](Lab-03-Networking) | VPC, subnets, security groups as code | The network, declared |
| [04 — State](Lab-04-State) | Remote state in S3, locking, workspaces | Shared state, safe teams |
| [05 — Testing & Safety](Lab-05-Testing-and-Safety) | Tests, policy checks, drift, import | Proving it works before it ships |
| [06 — Teams & Scale](Lab-06-Teams-and-Scale) | Module versions, moved blocks, state surgery | Growing up without breaking down |
| [Capstone](Capstone) | Build a full environment, break the state, recover it | Everything, end to end |

## The workflow

One loop, every lab: write it, plan it, read the plan, apply it, prove it outside Terraform.

```mermaid
flowchart LR
    classDef code fill:#1A1A1A,stroke:#4ADE80,stroke-width:2px,color:#E5E5E5
    classDef gate fill:#1A1A1A,stroke:#C9A86A,stroke-width:2px,color:#E5E5E5
    classDef live fill:#0F2A4A,stroke:#38BDF8,stroke-width:2px,color:#E5E5E5
    classDef you fill:#14532D,stroke:#22C55E,stroke-width:2px,color:#E5E5E5
    YOU[You — write HCL]:::you --> PLAN[terraform plan — read it]:::gate
    PLAN --> APPLY[terraform apply — build it]:::code
    APPLY --> STATE[State records the truth]:::live
    STATE --> PROVE[Prove it with the AWS CLI]:::live
    PROVE --> YOU
```

See [The Reference Cloud](The-Reference-Cloud) for the cloud itself: its services, its endpoints, and what "healthy" looks like.

## Current state

| Item | State |
| --- | --- |
| Labs | v1 shipped — Labs 00–06 and the capstone, all eight |
| Reference cloud | LocalStack on your laptop — S3, DynamoDB, IAM, VPC, EC2 (mock) |
| CI | Passing on `main` |
| Wiki | This wiki — pages live in `docs/wiki/`, published on push to `main` |

## Free, and not for sale

This project exists because the knowledge to run a cloud should not be locked behind a paywall or a certification. Nothing here is sold. If it helps you, the best way to pay it back is to share it with someone who needs it, or to open an issue when something is wrong.

## Where this wiki comes from

These pages live in the repository under `docs/wiki/`, and a workflow (`.github/workflows/wiki.yml`) publishes them here on every push to `main`. That means edits made in the wiki editor are overwritten — to fix a page, edit the file in `docs/wiki/` and open a pull request. See [Maintaining This Wiki](Maintaining-This-Wiki).

**Next:** [The Reference Cloud](The-Reference-Cloud)
