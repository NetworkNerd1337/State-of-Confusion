# Terraform and provider versions for this lab.
#
# The provider is pointed at LocalStack, not at real AWS. Every lab root
# in this repo carries the same block, so a lab works on its own.

terraform {
  required_version = ">= 1.17.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"

  # LocalStack accepts any credentials. These are fake on purpose — they
  # only work because the endpoint below is your laptop, not AWS.
  access_key = "test"
  secret_key = "test"

  # Skip the checks that only make sense against real AWS.
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  # LocalStack serves the S3 API on a path, not a virtual host.
  s3_use_path_style = true

  endpoints {
    s3       = "http://localhost:4566"
    dynamodb = "http://localhost:4566"
    iam      = "http://localhost:4566"
    ec2      = "http://localhost:4566"
    sts      = "http://localhost:4566"
  }
}
