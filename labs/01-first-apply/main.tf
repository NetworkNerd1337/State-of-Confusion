# Lab 01 — one bucket, created by Terraform.
#
# This is the smallest useful thing Terraform can do: one resource, one
# provider, one state file. Everything after this lab is the same shape,
# bigger.

resource "aws_s3_bucket" "first" {
  bucket        = var.bucket_name
  force_destroy = true

  tags = {
    Name      = var.bucket_name
    Lab       = "01-first-apply"
    ManagedBy = "terraform"
  }
}

resource "aws_s3_bucket_versioning" "first" {
  bucket = aws_s3_bucket.first.id

  versioning_configuration {
    status = "Enabled"
  }
}
