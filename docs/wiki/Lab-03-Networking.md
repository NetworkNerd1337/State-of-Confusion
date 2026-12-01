# Lab 03 — Networking

Build the reference cloud's network with one module call: a VPC, two availability zones, public and private subnets, an internet gateway, and a security group.

> **Purpose:** the network you know from Breaking Prod, declared in code.

| Time | Level | You need first |
| --- | --- | --- |
| 45 minutes | Novice | [Lab 02 — Variables and Modules](Lab-02-Variables-and-Modules) |

## The network

| Piece | Address |
| --- | --- |
| VPC | `10.20.0.0/16` |
| Public subnet, us-east-1a | `10.20.1.0/24` |
| Public subnet, us-east-1b | `10.20.2.0/24` |
| Private subnet, us-east-1a | `10.20.11.0/24` |
| Private subnet, us-east-1b | `10.20.12.0/24` |

Two availability zones is not decoration: a real service runs in both, so losing one zone is an incident, not an outage. Private subnets hold databases and application servers — nothing in them is reachable from the internet, and that is the point.

If you did Breaking Prod, compare this with the FRR reference network: `10.0.12.0/30` between routers there, `10.20.1.0/24` for a subnet here. Same CIDR math, different scale.

## The three ideas in the module

- **`for_each` over a map built from two lists** pairs availability zones with CIDR blocks by index. One resource block, two subnets. A third zone means one entry in each list, not a copied block.
- **References are the ordering.** The route table says `gateway_id = aws_internet_gateway.this.id`, so Terraform builds the gateway first. You never write the ordering yourself.
- **Outputs are the contract.** Anything that needs the network takes the module's outputs as inputs instead of hardcoding IDs.

## The honest limit

LocalStack's EC2 service on the free plan is a mock: the API accepts the calls and stores the records, but no packets are ever routed. Your VPC exists as API state. The Terraform is real — the same module pointed at real AWS builds a real network — but do not test whether packets flow, and do not test your security posture against LocalStack and call it done.

```mermaid
flowchart TB
    classDef net fill:#0F2A4A,stroke:#38BDF8,stroke-width:2px,color:#E5E5E5
    classDef gate fill:#1A1A1A,stroke:#C9A86A,stroke-width:2px,color:#E5E5E5
    IGW[Internet gateway]:::gate --> RT[Public route table — 0.0.0.0/0 → IGW]:::gate
    RT --> PUB1[Public 10.20.1.0/24 — us-east-1a]:::net
    RT --> PUB2[Public 10.20.2.0/24 — us-east-1b]:::net
    PRIV1[Private 10.20.11.0/24 — us-east-1a]:::net
    PRIV2[Private 10.20.12.0/24 — us-east-1b]:::net
```

The full steps, with the CLI verification, are in the [lab README](https://github.com/NetworkNerd1337/State-of-Confusion/blob/main/labs/03-networking/README.md).

**Next:** [Lab 04 — State](Lab-04-State)
