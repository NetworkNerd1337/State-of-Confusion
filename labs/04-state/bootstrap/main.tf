# Bootstrap — the two resources every other lab's state will live in.
#
# Remote state needs a place to live before anything can use it, so the
# bucket and the lock table are created by this tiny root, with its own
# local state, before Lab 04's main root migrates to them.
#
# The bucket has versioning on: if a state file is ever corrupted, the
# previous version is still in the bucket. That is the cheapest disaster
# recovery in this whole series.

resource "aws_s3_bucket" "state" {
  bucket        = "soc-terraform-state"
  force_destroy = true

  tags = {
    Name      = "soc-terraform-state"
    Purpose   = "terraform-state"
    ManagedBy = "terraform"
  }
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_dynamodb_table" "locks" {
  name         = "soc-terraform-locks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Name      = "soc-terraform-locks"
    Purpose   = "terraform-state-locking"
    ManagedBy = "terraform"
  }
}

output "state_bucket" {
  description = "Name of the bucket that holds remote state."
  value       = aws_s3_bucket.state.id
}

output "lock_table" {
  description = "Name of the DynamoDB table used for state locking."
  value       = aws_dynamodb_table.locks.name
}
