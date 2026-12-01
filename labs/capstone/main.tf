# Capstone — the full environment, built from the series' modules.
#
# VPC + website bucket + data table + app role. Everything in this file
# was introduced in an earlier lab; the capstone adds nothing new except
# the combination, and the break in step 3.

locals {
  name_prefix = "soc-${var.environment}"
}

module "network" {
  source = "../../modules/vpc"

  name_prefix          = local.name_prefix
  cidr_block           = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

module "website_bucket" {
  source = "../../modules/s3-bucket"

  bucket_name = "${local.name_prefix}-website"
  versioning  = true

  tags = {
    Environment = var.environment
    App         = "capstone"
  }
}

module "assets_bucket" {
  source = "../../modules/s3-bucket"

  bucket_name = "${local.name_prefix}-assets"
  versioning  = true

  tags = {
    Environment = var.environment
    App         = "capstone"
  }
}

resource "aws_dynamodb_table" "app_data" {
  name         = "${local.name_prefix}-app-data"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Environment = var.environment
    App         = "capstone"
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_role" "app" {
  name = "${local.name_prefix}-app-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Environment = var.environment
    App         = "capstone"
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_role_policy" "app_s3_read" {
  name = "${local.name_prefix}-app-s3-read"
  role = aws_iam_role.app.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:GetObject",
        "s3:ListBucket",
      ]
      Resource = [
        module.website_bucket.bucket_arn,
        "${module.website_bucket.bucket_arn}/*",
        module.assets_bucket.bucket_arn,
        "${module.assets_bucket.bucket_arn}/*",
      ]
    }]
  })
}
