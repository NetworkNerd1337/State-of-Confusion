# Lab 02 — Variables and Modules

Turn Lab 01's hand-built bucket into a reusable module, then call it twice — one bucket for data, one for logs — with different inputs.

> **Purpose:** stop copying code; start calling it.

| Time | Level | You need first |
| --- | --- | --- |
| 45 minutes | Novice | [Lab 01 — First Apply](Lab-01-First-Apply) |

## The three kinds of values

Learners mix these up more than anything else in Terraform, so here they are, once:

- **Variables** are inputs. They come from outside: defaults, `.tfvars` files, `-var` on the command line. The module declares what it accepts; the caller decides the values.
- **Locals** are computed once, inside the configuration, and shared everywhere. The common tags in this lab are a local: change them in one place, both buckets pick them up.
- **Outputs** are what a module or a root hands back. Other code reads them; humans read them in the apply output.

## Why a module has no provider block

Modules inherit the provider configuration from the root that calls them. That is why every lab root carries its own `versions.tf` and the modules carry none. A module that set its own provider would only ever work against one cloud — the opposite of reusable.

## The validation lesson

The lab's `environment` variable only allows `dev`, `staging`, or `prod`. Try `banana` and Terraform refuses before it talks to the cloud. That is the cheapest place a bad value can fail: in your terminal, in seconds, with a message you wrote. The expensive place is halfway through an apply.

## The renaming lesson

The lab also shows, by accident on purpose, that names from variables are powerful and dangerous: change `environment` from `dev` to `staging` and the plan proposes replacing both buckets, because their names contain the environment. Do not apply that plan. Renaming a bucket destroys the old one and its contents — Lab 06 is where you learn to rename safely.

The full steps, with the module call and the validation demo, are in the [lab README](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/labs/02-variables-and-modules/README.md).

**Next:** [Lab 03 — Networking](Lab-03-Networking)
