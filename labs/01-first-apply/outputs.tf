output "bucket_name" {
  description = "The name of the bucket Terraform created."
  value       = aws_s3_bucket.first.id
}

output "bucket_arn" {
  description = "The ARN of the bucket — the form other resources use to refer to it."
  value       = aws_s3_bucket.first.arn
}
