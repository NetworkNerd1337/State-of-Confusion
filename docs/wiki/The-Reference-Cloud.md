# The Reference Cloud

The one cloud every lab builds. A mock AWS cloud on your laptop — LocalStack emulating the AWS APIs — with one network, a state bucket, and an app environment built on top.

> **Purpose:** know exactly what you are building before you build it.

| Time | Level | You need first |
| --- | --- | --- |
| 15 minutes | Novice | Nothing |

## Diagram

```mermaid
flowchart TB
    classDef cloud fill:#1A1A1A,stroke:#4ADE80,stroke-width:2px,color:#E5E5E5
    classDef net fill:#0F2A4A,stroke:#38BDF8,stroke-width:2px,color:#E5E5E5
    classDef state fill:#1A1A1A,stroke:#C9A86A,stroke-width:2px,color:#E5E5E5
    classDef you fill:#14532D,stroke:#22C55E,stroke-width:2px,color:#E5E5E5
    YOU[You — terraform on your laptop]:::you --> LS[LocalStack — localhost:4566]:::cloud
    LS --> S3[S3 — buckets and state]:::cloud
    LS --> DDB[DynamoDB — lock table and app data]:::cloud
    LS --> IAM[IAM — roles and policies]:::cloud
    LS --> VPC[VPC 10.20.0.0/16]:::net
    VPC --> PUB[Public subnets — 10.20.1.0/24, 10.20.2.0/24]:::net
    VPC --> PRIV[Private subnets — 10.20.11.0/24, 10.20.12.0/24]:::net
    VPC --> SG[Web security group — 80/443 in]:::net
    S3 -.-> ST[State bucket — soc-terraform-state]:::state
    DDB -.-> LK[Lock table — soc-terraform-locks]:::state
```

## Services

LocalStack's free Hobby plan covers every service these labs use. The plan is determined by your auth token — a free account, no card, no billing.

| Service | What the labs use it for | Free plan |
| --- | --- | --- |
| S3 | Buckets, and the remote state bucket | Yes |
| DynamoDB | State locking, and the capstone's app table | Yes |
| IAM | Roles and policies | Yes — APIs work, policies are not enforced |
| EC2 (VPC, subnets, security groups) | The network, as API records | Yes — CRUD only |
| EC2 (instances) | Nothing in these labs | Mock only — the API answers, no machine runs |
| STS | Identity checks | Yes |

Two honest limits, both documented in the labs:

- **EC2 instances are mocked.** The API answers and the state records them, but no real machine runs behind them. Real instances need the paid Base plan's Docker backend. These labs never need one.
- **The network is API state, not a real network.** The VPC, subnets, and routes exist and answer queries, but LocalStack does not route packets between them, and security groups are recorded, not enforced. The Terraform is real; the packets are not.

## Endpoints

Everything is on one port:

| What | Where |
| --- | --- |
| All AWS APIs | `http://localhost:4566` |
| Health check | `http://localhost:4566/_localstack/health` |
| Region | `us-east-1` (LocalStack's fake region) |
| Account | `000000000000` (LocalStack's fake account) |
| Credentials | `test` / `test` — fake on purpose |

If the account in `aws sts get-caller-identity` is ever a real 12-digit number, stop — you are pointed at real AWS.

## Addressing

| Piece | Address |
| --- | --- |
| VPC | `10.20.0.0/16` |
| Public subnet, us-east-1a | `10.20.1.0/24` |
| Public subnet, us-east-1b | `10.20.2.0/24` |
| Private subnet, us-east-1a | `10.20.11.0/24` |
| Private subnet, us-east-1b | `10.20.12.0/24` |
| State bucket | `soc-terraform-state` |
| Lock table | `soc-terraform-locks` |

The range is the Breaking Prod reference network's shape in a new block — same CIDR math, now declared in HCL instead of router configs.

## What "healthy" looks like

LocalStack running, five services up:

```bash
curl -s http://localhost:4566/_localstack/health | python3 -m json.tool
```

Example output (abridged):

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

Healthy means three things:

- The health endpoint lists all five services as `running`.
- `aws sts get-caller-identity` returns account `000000000000`.
- `terraform plan` in any lab directory shows a plan instead of a connection error.

The code that builds this cloud lives in [`modules/vpc/`](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/modules/vpc/main.tf) and [`modules/s3-bucket/`](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/modules/s3-bucket/main.tf), and the state bootstrap in [`labs/04-state/bootstrap/`](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/labs/04-state/bootstrap/main.tf).

**Next:** [Lab 00 — Setup](Lab-00-Setup)
