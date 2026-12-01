# Lab 03 — the reference cloud's network, declared in code.
#
# One VPC module call produces the whole network: VPC, internet gateway,
# four subnets, a public route table, and a web security group. The
# addressing is the Breaking Prod reference network's shape in a new
# range — same CIDR math, written in HCL instead of router configs.

module "network" {
  source = "../../modules/vpc"

  name_prefix          = "soc-${var.environment}"
  cidr_block           = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}
