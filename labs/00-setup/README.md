# Lab 00 — Setup

## Objective

Install the toolchain and prove your machine is ready: Terraform, Docker, the AWS CLI, Git, and a LocalStack account. By the end, a check script reports 10 green checks, and LocalStack answers on your laptop.

## What you will learn

- What each tool in the chain does and why it is there
- How to get a free LocalStack account and auth token (no card, no billing)
- How to start LocalStack and prove it is listening

## Prerequisites

- A laptop running Linux, or WSL2 on Windows, or macOS with Docker Desktop
- About 30 minutes

## The toolchain

| Tool | What it does here |
| --- | --- |
| Terraform 1.17.2 | The CLI that reads your `.tf` files and drives the AWS provider |
| Docker Engine 24+ | Runs LocalStack — the whole mock cloud is one container |
| LocalStack | Emulates the AWS APIs on `http://localhost:4566` |
| AWS CLI v2 | Talks to LocalStack exactly like it talks to real AWS |
| Git | Cloning this repo, branching in later labs |

Terraform is the only tool that is new to most learners. The rest you may already have; the check script tells you what is missing instead of making you guess.

## Steps

### 1. Install Terraform 1.17.2

Download the release for your platform from HashiCorp and check its SHA-256 sum, then put the binary on your `PATH`:

```bash
curl -LO https://releases.hashicorp.com/terraform/1.17.2/terraform_1.17.2_linux_amd64.zip
curl -LO https://releases.hashicorp.com/terraform/1.17.2/terraform_1.17.2_SHA256SUMS
sha256sum -c --ignore-missing terraform_1.17.2_SHA256SUMS
unzip terraform_1.17.2_linux_amd64.zip
sudo mv terraform /usr/local/bin/
terraform version
```

Example output (the version line is what matters):

```text
Terraform v1.17.2
on linux_amd64
```

On macOS, use the `darwin_arm64` (Apple silicon) or `darwin_amd64` (Intel) zip instead, and put the binary somewhere on your `PATH`. On Windows, use WSL2 and follow the Linux steps inside it.

### 2. Install Docker Engine

Follow the Docker docs for your OS. Then prove the daemon answers:

```bash
docker run hello-world
```

If that fails with a permission error on Linux, add your user to the `docker` group and log back in — do not run Docker as root for these labs.

### 3. Install the AWS CLI v2

Follow the AWS docs for your OS, then check it:

```bash
aws --version
```

The labs never point the AWS CLI at real AWS. Every command passes `--endpoint-url http://localhost:4566`, or sets `AWS_ENDPOINT_URL` once, so the CLI talks to LocalStack instead.

### 4. Create a free LocalStack account and get your auth token

Since March 2026, LocalStack requires an account to run — even the free plan. Create one at [localstack.cloud](https://localstack.cloud) (no card, no billing) and copy your auth token from the dashboard.

Export it in your shell:

```bash
export LOCALSTACK_AUTH_TOKEN=ls-...your-token...
```

Put it in your shell profile (`.bashrc`, `.zshrc`) so it survives new terminals. Never paste it into a chat, an issue, or a Terraform file.

### 5. Start LocalStack

Run the mock cloud as one container. The image is pinned to a version verified for these labs:

```bash
docker run -d --name localstack \
  -p 4566:4566 \
  -e LOCALSTACK_AUTH_TOKEN="$LOCALSTACK_AUTH_TOKEN" \
  -e SERVICES=s3,ec2,iam,dynamodb,sts \
  -v /var/run/docker.sock:/var/run/docker.sock \
  localstack/localstack:2026.11.1
```

The `SERVICES` list keeps startup fast by loading only the services these labs use. The Docker socket mount is required — LocalStack uses it for Lambda and for the EC2 Docker backend on paid plans.

Wait for it to be ready, then ask it what it is:

```bash
curl -s http://localhost:4566/_localstack/health | python3 -m json.tool
```

Example output (abridged — the real response lists every service):

```json
{
  "services": {
    "s3": "running",
    "dynamodb": "running",
    "iam": "running",
    "ec2": "running",
    "sts": "running"
  }
}
```

If a service says `starting`, wait a few seconds and ask again.

### 6. Talk to it with the AWS CLI

LocalStack accepts the same fake credentials everywhere in these labs:

```bash
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
export AWS_ENDPOINT_URL=http://localhost:4566

aws sts get-caller-identity
```

Example output:

```json
{
  "UserId": "AKIAIOSFODNN7EXAMPLE",
  "Account": "000000000000",
  "Arn": "arn:aws:iam::000000000000:user/test"
}
```

Account `000000000000` is LocalStack's fake account. If you ever see a real 12-digit account here, stop — you are pointed at real AWS.

### 7. Run the check script

This lab ships a script that checks all ten items and tells you what is missing:

```bash
./labs/00-setup/check-env.sh
```

Fix anything it reports as FAIL, then run it again until every check passes.

## Expected output

- `terraform version` reports 1.17.2
- `docker run hello-world` works
- `aws --version` reports AWS CLI v2
- The LocalStack health endpoint lists s3, dynamodb, iam, ec2, and sts as `running`
- `aws sts get-caller-identity` returns account `000000000000`
- `check-env.sh` reports 10 passes

## Check your work

- [ ] Terraform 1.17.2 is installed and on your `PATH`
- [ ] Docker daemon answers
- [ ] AWS CLI v2 is installed
- [ ] `LOCALSTACK_AUTH_TOKEN` is set and LocalStack started with it
- [ ] The health endpoint shows the five lab services running
- [ ] `check-env.sh` reports 10 passes
