# Lab 06 — the lab's environment, built to be renamed and repaired.
#
# A VPC and a data bucket, same as Lab 05 without the hardening
# resources. The exercises in the README rename the bucket module, break
# the state on purpose, and recover it — so this root is deliberately
# small: fewer resources, clearer surgery.

module "network" {
  source = "../../modules/vpc"

  name_prefix          = "soc-${var.environment}"
  cidr_block           = "10.20.0.0/16"
  availability_zones   = ["us-east-1a", "us-east-1b"]
  public_subnet_cidrs  = ["10.20.1.0/24", "10.20.2.0/24"]
  private_subnet_cidrs = ["10.20.11.0/24", "10.20.12.0/24"]
}

module "data_bucket" {
  source = "../../modules/s3-bucket"

  bucket_name = "soc-${var.environment}-lab06-data"
  versioning  = true

  tags = {
    Environment = var.environment
    Lab         = "06-teams-and-scale"
  }
}
