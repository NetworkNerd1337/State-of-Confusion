# State of Confusion

Terraform and infrastructure as code, against a mock cloud that can't send you a bill.

You declare a whole mock cloud in Terraform against LocalStack: networks, storage, a database and identity. Then you review it in a pipeline, break the state file on purpose, and recover it. No cloud bill, ever. It's written for novice to intermediate folks, and it costs $0.

[![License](https://img.shields.io/badge/license-Apache--2.0-blue?style=flat)](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/LICENSE) [![CI](https://img.shields.io/github/actions/workflow/status/NetworkNerd1337/State-of-Confusion/ci.yml?branch=main&label=CI&style=flat)](https://github.com/NetworkNerd1337/State-of-Confusion/actions)

## The series

This is one of six labs in the [Cloud Ops Series](https://ryanthomashuff.com/learning-labs/cloud-ops/). Same formula every time: one thing, built up lab by lab, on your laptop, for $0. Pick one, start at Lab 00, and go in order.

1. [Breaking Prod](https://github.com/NetworkNerd1337/Breaking-Prod): network automation with Python, Netmiko and Ansible
2. [Deploy on Friday](https://github.com/NetworkNerd1337/Deploy-on-Friday): CI/CD, shipping a Flask app through a real pipeline
3. **State of Confusion** (this repo): Terraform and infrastructure as code, against LocalStack
4. [Hallucination Station](https://github.com/NetworkNerd1337/Hallucination-Station): LLM apps on local models (RAG, evals, prompt injection)
5. [Assume Breach](https://github.com/NetworkNerd1337/Assume-Breach): blue-team detection with Wazuh, Atomic Red Team and Sigma
6. [CrashLoopBackOff](https://github.com/NetworkNerd1337/CrashLoopBackOff): Kubernetes, broken on purpose

## Who this is for

- Anyone who configures cloud resources by clicking and wants to stop.
- Network engineers who know subnets and routing and want to declare them as code instead of typing them into a console.
- Anyone curious about DevOps who would rather learn infrastructure as code by building a real cloud than by reading about it.

You do not need a cloud account, a server, or any hardware. You need a laptop and a free LocalStack account.

## Pick a path

| If you are… | Start here |
| --- | --- |
| New to Terraform entirely | [Lab 00: Setup](Lab-00-Setup) (do it first, then [Lab 01: First Apply](Lab-01-First-Apply)) |
| A network engineer who knows subnets | [Lab 03: Networking](Lab-03-Networking), then [Lab 04: State](Lab-04-State) |
| Want to understand the cloud before touching anything | [The Reference Cloud](The-Reference-Cloud) |
| Building your own copy of the labs | [Lab 00: Setup](Lab-00-Setup) |
| Looking something up | [Glossary](Glossary) or [Troubleshooting](Troubleshooting) |
| Want the whole journey in order | [Reading Order](Reading-Order) |

## The labs

One cloud, progressively built as code. Every lab after Lab 01 builds the same reference cloud.

| Lab | What you do | What you learn |
| --- | ----------- | -------------- |
| [00: Setup](Lab-00-Setup) | Install Terraform, Docker, LocalStack; verify your machine | The toolchain, and how to prove it works |
| [01: First Apply](Lab-01-First-Apply) | Create an S3 bucket; read the state file | Resources, plan/apply/destroy, state |
| [02: Variables & Modules](Lab-02-Variables-and-Modules) | Variables, outputs, locals, your first module | Reuse, inputs and outputs |
| [03: Networking](Lab-03-Networking) | VPC, subnets, security groups as code | The network, declared |
| [04: State](Lab-04-State) | Remote state in S3, locking, workspaces | Shared state, safe teams |
| [05: Testing & Safety](Lab-05-Testing-and-Safety) | Tests, policy checks, drift, import | Proving it works before it ships |
| [06: Teams & Scale](Lab-06-Teams-and-Scale) | Module versions, moved blocks, state surgery | Growing up without breaking down |
| [Capstone](Capstone) | Build a full environment, break the state, recover it | Everything, end to end |

## The workflow

One loop, every lab: write it, plan it, read the plan, apply it, prove it outside Terraform.

```mermaid
flowchart LR
    classDef code fill:#1A1A1A,stroke:#4ADE80,stroke-width:2px,color:#E5E5E5
    classDef gate fill:#1A1A1A,stroke:#C9A86A,stroke-width:2px,color:#E5E5E5
    classDef live fill:#0F2A4A,stroke:#38BDF8,stroke-width:2px,color:#E5E5E5
    classDef you fill:#14532D,stroke:#22C55E,stroke-width:2px,color:#E5E5E5
    YOU[You: write HCL]:::you --> PLAN[terraform plan (read it]:::gate
    PLAN --> APPLY[terraform apply) build it]:::code
    APPLY --> STATE[State records the truth]:::live
    STATE --> PROVE[Prove it with the AWS CLI]:::live
    PROVE --> YOU
```

See [The Reference Cloud](The-Reference-Cloud) for the cloud itself: its services, its endpoints, and what "healthy" looks like.

## Free, and not for sale

This project exists because the knowledge to run a cloud should not be locked behind a paywall or a certification. Nothing here is sold. If it helps you, the best way to pay it back is to share it with someone who needs it, or to open an issue when something is wrong.

## Where this wiki comes from

These pages live in the repository under `docs/wiki/`, and a workflow (`.github/workflows/wiki.yml`) publishes them here on every push to `main`. That means edits made in the wiki editor are overwritten. To fix a page, edit the file in `docs/wiki/` and open a pull request. See [Maintaining This Wiki](Maintaining-This-Wiki).

**Next:** [The Reference Cloud](The-Reference-Cloud)
