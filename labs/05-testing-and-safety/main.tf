# Lab 05 — the lab's own little environment, built to be tested.
#
# A VPC from the module, a data bucket from the module, and two hardening
# resources the Checkov step of this lab is about: a public access block
# and KMS encryption. Step 3 of the README has you comment the two
# hardening resources out, watch Checkov fail, and put them back.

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

  bucket_name = "soc-${var.environment}-lab05-data"
  versioning  = true

  tags = {
    Environment = var.environment
    Lab         = "05-testing-and-safety"
  }
}

data "aws_caller_identity" "current" {}

resource "aws_kms_key" "data" {
  description             = "Encrypts the Lab 05 data bucket. One key per environment, never shared."
  deletion_window_in_days = 7
  enable_key_rotation     = true

  # An explicit policy: without one, AWS applies a default policy that
  # Checkov cannot see. This is the standard minimal policy — the
  # account's root user administers the key, and nothing else is granted
  # here. The bucket's encryption configuration grants the use.
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "Allow account root to administer the key"
      Effect = "Allow"
      Principal = {
        AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
      }
      Action   = "kms:*"
      Resource = "*"
    }]
  })

  tags = {
    Environment = var.environment
    Lab         = "05-testing-and-safety"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "data" {
  bucket = module.data_bucket.bucket_name

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.data.arn
    }
  }
}

resource "aws_s3_bucket_public_access_block" "data" {
  bucket = module.data_bucket.bucket_name

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
