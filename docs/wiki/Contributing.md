# Contributing

How to report a mistake or add a lab.

> **Purpose:** the fastest contribution is a good issue.

| Time | Level | You need first |
| --- | --- | --- |
| 5 minutes | Novice | Nothing |

## Reporting a mistake

Something wrong, a command that failed, a confusing explanation, or a topic you wish was here? Open an issue on GitHub and include:

1. Which lab and which step (for example, "Lab 03, step 4").
2. The exact command you ran and the exact error you got — copy and paste, do not paraphrase.
3. Your environment: OS, Docker version (`docker --version`), Terraform version (`terraform version`), LocalStack version (the image tag you run).

Before opening an issue, check that LocalStack is running (`curl http://localhost:4566/_localstack/health`) and that you are in the lab directory you think you are in.

## What never to put in an issue

Never paste credentials, tokens, private keys, account names, real public IP addresses, or real hostnames. The labs use only fake credentials (`test` / `test`) and lab addresses (`10.20.0.0/16`) — keep it that way. Security problems go to the repository owner privately, not through a public issue.

## Contributing a fix or a lab

1. Fork the repository and create a branch for your change (`git checkout -b fix/lab-03-typo`).
2. Keep changes small and focused — one lab, one idea per pull request.
3. Every Terraform file must pass. Before opening a pull request, run `terraform fmt -check -recursive`, `terraform init -backend=false` and `terraform validate` in every directory you touched, and `terraform test` where tests exist.
4. Every file a lab README references must exist at the path the README states.
5. No placeholder text, no fake outputs. If a step cannot be tested, say so in the README and mark which output comes from documentation rather than a live run.

The full rules are in [CONTRIBUTING.md](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/CONTRIBUTING.md).
