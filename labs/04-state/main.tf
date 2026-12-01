# Lab 04 — the same network as Lab 03, but its state lives in S3.
#
# The only difference from Lab 03 is where the state goes. The network
# is identical; the safety is not. The name prefix comes from the
# workspace, so the dev and prod workspaces build two separate networks
# from this one directory.

locals {
  name_prefix = "soc-${terraform.workspace}"
}

module "network" {
  source = "../../modules/vpc"

  name_prefix          = local.name_prefix
  cidr_block           = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}
