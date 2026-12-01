# Roadmap

Where State of Confusion goes next. Everything here is planned, not promised.

> **Purpose:** the future of the series, in one place.

| Time | Level | You need first |
| --- | --- | --- |
| 5 minutes | Novice | Nothing |

## Planned

- **Real AWS free-tier track** — the same labs, pointed at a real AWS account inside the free tier, with a cost guardrail chapter (budgets, alarms, and how to tear everything down so the bill stays at zero). The LocalStack labs stay exactly as they are; the track is an add-on, not a replacement.
- **Terragrunt** — thin wrappers over the same modules: DRY backends, environment promotion, and `run-all` across the dev/prod roots.
- **OpenTofu** — the same spine, run with the open-source Terraform fork, with a page on where the two diverge and how to tell which one you are running.
- **Policy-as-code deep dive** — a full lab on Checkov custom checks and Terraform Policy (generally available in Terraform 1.17), including writing a check that fails a plan, not just scanning after the fact.
- **Multi-region** — the VPC module extended to a second region with provider aliases, and what breaks when a module assumes one region.
- **State deep dive** — a lab on state file anatomy: reading raw state JSON, what each field means, and the recovery playbook from Lab 06 applied to a bigger mess.

## Out of scope

- Anything that needs a paid LocalStack plan or a real AWS bill to complete. The core labs stay free forever.
- Provider coverage beyond AWS and Docker. Other clouds get their own lab series.

The full roadmap is in [ROADMAP.md](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/ROADMAP.md).

**Next:** [Maintaining This Wiki](Maintaining-This-Wiki)
