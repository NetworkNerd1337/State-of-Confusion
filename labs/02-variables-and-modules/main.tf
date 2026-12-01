# Lab 02 — the same bucket, twice, from one module.
#
# Lab 01 built a bucket by hand. Here the bucket becomes a module, and
# this root calls it twice: one bucket for data, one for logs. Same code,
# different inputs — that is the whole idea of a module.

module "data_bucket" {
  source = "../../modules/s3-bucket"

  bucket_name = "soc-${var.environment}-data"
  versioning  = true

  tags = local.common_tags
}

module "logs_bucket" {
  source = "../../modules/s3-bucket"

  bucket_name = "soc-${var.environment}-logs"
  versioning  = false

  tags = local.common_tags
}

locals {
  # Tags every resource in this root shares. Change them once, here,
  # and both buckets pick them up.
  common_tags = {
    Environment = var.environment
    Project     = "state-of-confusion"
    Lab         = "02-variables-and-modules"
    ManagedBy   = "terraform"
  }
}
