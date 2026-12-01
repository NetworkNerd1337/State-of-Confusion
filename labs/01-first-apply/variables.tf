variable "bucket_name" {
  description = "Name of the bucket to create. On real AWS bucket names are globally unique — two accounts cannot own the same name. In LocalStack any name works, but keep the habit."
  type        = string
  default     = "soc-first-apply"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "Bucket names must be 3-63 characters, lowercase letters, numbers, dots, and hyphens, starting and ending with a letter or number."
  }
}

variable "region" {
  description = "AWS region. LocalStack pretends to be us-east-1 regardless, but the provider still wants a region."
  type        = string
  default     = "us-east-1"
}
