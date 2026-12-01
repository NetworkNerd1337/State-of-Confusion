# S3 bucket module — one versioned bucket, nothing else.
#
# Used by Lab 02 (twice, to show reuse) and the capstone. Lab 01 builds
# the same bucket by hand first, so you can see what the module is hiding.

variable "bucket_name" {
  description = "Name of the bucket. On real AWS this must be globally unique; in LocalStack any name works."
  type        = string
}

variable "versioning" {
  description = "Whether to keep old versions of every object."
  type        = bool
  default     = true
}

variable "force_destroy" {
  description = "Delete the bucket even when it still holds objects. True here so learners can always destroy their lab; on real AWS, think twice."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply to the bucket."
  type        = map(string)
  default     = {}
}

resource "aws_s3_bucket" "this" {
  bucket        = var.bucket_name
  force_destroy = var.force_destroy

  tags = merge(var.tags, {
    ManagedBy = "terraform"
  })
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id

  versioning_configuration {
    status = var.versioning ? "Enabled" : "Suspended"
  }
}

output "bucket_name" {
  description = "The name of the bucket."
  value       = aws_s3_bucket.this.id
}

output "bucket_arn" {
  description = "The ARN of the bucket."
  value       = aws_s3_bucket.this.arn
}
