# Lab 03 — Networking

## Objective

Build the reference cloud's network with one module call: a VPC, two availability zones, public and private subnets, an internet gateway, and a security group. If you did Breaking Prod, the addressing will look familiar — the difference is that this time it is declared in code.

## What you will learn

- What a VPC, a subnet, a route table, and a security group actually are
- How CIDR blocks carve a network into pieces
- How `for_each` turns one resource block into many resources
- The honest limit of a mock cloud: what LocalStack emulates and what it only records

## Prerequisites

- Lab 02 done: you can call a module and explain what its inputs and outputs do

## The network

| Piece | Address | What it is |
| --- | --- | --- |
| VPC | `10.20.0.0/16` | The whole private network — 65,536 addresses |
| Public subnet, us-east-1a | `10.20.1.0/24` | Reachable from the internet through the gateway |
| Public subnet, us-east-1b | `10.20.2.0/24` | Same, in the second zone |
| Private subnet, us-east-1a | `10.20.11.0/24` | No route to the internet |
| Private subnet, us-east-1b | `10.20.12.0/24` | Same, in the second zone |
| Web security group | — | Allows 80 and 443 in, everything out |

Two availability zones is not decoration: a real service runs in both, so losing one zone is an incident, not an outage. The private subnets are where databases and application servers live — nothing in them is reachable from the internet, and that is the point.

If you did Breaking Prod, compare this table with the FRR reference network: `10.0.12.0/30` between routers there, `10.20.1.0/24` for a subnet here. Same CIDR math, different scale. A `/24` holds 256 addresses; a `/30` holds 4. The VPC's `/16` holds 256 `/24`s, and this lab uses four of them.

## Steps

### 1. Read the module

Open `modules/vpc/main.tf` and find the three ideas that do the heavy lifting:

- **`for_each` over a map built from two lists.** The public subnets come from pairing `availability_zones` with `public_subnet_cidrs` by index: `us-east-1a` gets `10.20.1.0/24`, `us-east-1b` gets `10.20.2.0/24`. One resource block, two subnets. Adding a third zone means adding one entry to each list, not copying a block.
- **References instead of IDs.** The route table says `gateway_id = aws_internet_gateway.this.id`. Terraform reads that as a dependency: the gateway must exist before the route table. You never write the ordering yourself — the references are the ordering.
- **Outputs as the contract.** The module outputs the VPC ID, the subnet IDs, and the security group ID. Anything that needs the network — the capstone's website bucket pattern, a future EC2 instance — takes those outputs as inputs instead of hardcoding IDs.

### 2. Apply it

```bash
cd labs/03-networking
terraform init
terraform plan
terraform apply
```

The plan shows the VPC, the gateway, four subnets, a route table, two associations, and a security group — ten resources from one module call.

### 3. Prove it with the AWS CLI

```bash
aws --endpoint-url http://localhost:4566 ec2 describe-vpcs \
  --filters "Name=cidr-block,Values=10.20.0.0/16" \
  --query 'Vpcs[].VpcId' --output text

aws --endpoint-url http://localhost:4566 ec2 describe-subnets \
  --filters "Name=vpc-id,Values=$(terraform output -raw vpc_id)" \
  --query 'Subnets[].[AvailabilityZone,CidrBlock]' --output table
```

Example output (IDs are assigned by LocalStack, so yours will differ):

```text
------------------------------------------------------
|                   DescribeSubnets                  |
+---------------+------------------------------------+
|  us-east-1a   |  10.20.1.0/24                      |
|  us-east-1a   |  10.20.11.0/24                     |
|  us-east-1b   |  10.20.2.0/24                      |
|  us-east-1b   |  10.20.12.0/24                     |
+---------------+------------------------------------+
```

### 4. Understand the honest limit

LocalStack's EC2 service on the free Hobby plan is a **mock**: the API accepts the calls, stores the records, and answers queries — but no packets are ever routed. Your VPC exists as API state. Nothing can ping across it, because there is nothing to ping: real EC2 instances need the paid Base plan's Docker backend.

That does not make this lab fake. The Terraform is real: the same module, pointed at a real AWS account, builds a real network. What you are learning — the shapes, the references, the outputs, the CIDR math — transfers unchanged. What you are not learning here is whether the packets flow, and the lab says so rather than letting you assume it.

The same applies to the security group: the rules are recorded and returned by the API, but nothing enforces them in LocalStack. On real AWS they are enforced by the hypervisor. Do not test your security posture against LocalStack and call it done.

### 5. Destroy

```bash
terraform destroy
```

## Expected output

- `terraform plan` shows 10 to add
- The outputs list a VPC ID, two public subnet IDs, two private subnet IDs, and a security group ID
- `describe-subnets` shows all four subnets in the right zones with the right CIDRs
- `terraform destroy` removes the whole network

## Check your work

- [ ] You can explain what a VPC, a subnet, a route table, and a security group each do
- [ ] You can say why two availability zones matter
- [ ] You can explain what `for_each` did in the module, in your own words
- [ ] You verified the subnets with the AWS CLI, not just with Terraform
- [ ] You can state the mock limit: API records, no real routing
- [ ] The network is destroyed
