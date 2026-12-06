# Troubleshooting

Failure modes people actually hit in these labs: the symptom, the likely cause, and what to try. If yours isn't here, open an issue; that's how this page grows.

> **Purpose:** the fastest page in the wiki when something is red.

| Time | Level | You need first |
| --- | --- | --- |
| As needed | Novice | The lab you are stuck in |

## LocalStack does not start

**Symptom:** `docker run` exits, or the health endpoint never answers.

**Fix:** check `docker logs localstack` first. The most common cause is a missing or wrong `LOCALSTACK_AUTH_TOKEN`, since March 2026, LocalStack requires a free account token to run. Export it and start the container again. The second most common cause is port 4566 already in use: stop the other LocalStack container (`docker ps` to find it).

## `terraform init` cannot download the provider

**Symptom:** `Failed to query available provider packages` or a timeout.

**Fix:** check your internet connection and try again; the registry is usually the problem, not your files. If you are behind a proxy, Terraform needs `HTTPS_PROXY` set, the same as any other tool.

## `Error acquiring the state lock`

**Symptom:** a plan or apply refuses with a lock error.

**Fix:** read the error: it prints the lock ID and who holds it. If it is your own killed apply, clear it with `terraform force-unlock <LOCK-ID>`. If it is a teammate's apply that is still running, wait. Never force-unlock a lock you do not know is stale.

## `terraform plan` wants to destroy everything

**Symptom:** a plan shows every resource being destroyed and recreated.

**Fix:** you are almost certainly in the wrong directory, the wrong workspace (`terraform workspace list`), or pointed at the wrong backend. Stop, check `terraform workspace show` and which directory you are in, and read the plan before you touch anything. If you renamed a resource, you need a `moved` block, see [Lab 06: Teams and Scale](Lab-06-Teams-and-Scale).

## `Invalid value for variable`

**Symptom:** a validation error naming a variable.

**Fix:** the value you passed does not satisfy the variable's validation block. Read the error message; it says what is allowed. In Lab 02, `environment` only allows `dev`, `staging`, or `prod`.

## Checkov reports failures you do not understand

**Symptom:** a wall of `FAILED` lines with check IDs like `CKV_AWS_145`.

**Fix:** read one at a time. Each check names what it wants and links to a guide. Decide fix or accept for each. Lab 05 walks through the list for its own directory. Never silence a check you have not read.

## `terraform test` fails with a mock error

**Symptom:** `Mock provider "aws" is not configured` or a missing mock resource.

**Fix:** every resource the tested module uses needs a `mock_resource` block in the test file, with the attributes the module reads. Add the missing mock, with the values the assertions need.

## The plan is empty but the cloud is wrong

**Symptom:** `No changes`, yet the resource in the cloud is not what you expect.

**Fix:** the state and the cloud agree with each other but not with reality, something changed the cloud and the state together, or the state is stale. Run `terraform plan -refresh-only` to re-read the cloud into the state, then plan again. If the drift is real, the next plan will show it.

## `No space left on device` during `terraform init`

**Symptom:** the provider download fails with no space.

**Fix:** the AWS provider is large. Clear Terraform's plugin cache (`~/.terraform.d/plugin-cache`) and make sure your home directory has room. Do not put the plugin cache on `/tmp`, on many systems it is a small in-memory filesystem.
