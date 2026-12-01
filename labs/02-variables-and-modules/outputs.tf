output "data_bucket_name" {
  description = "Name of the data bucket."
  value       = module.data_bucket.bucket_name
}

output "logs_bucket_name" {
  description = "Name of the logs bucket."
  value       = module.logs_bucket.bucket_name
}

output "data_bucket_arn" {
  description = "ARN of the data bucket."
  value       = module.data_bucket.bucket_arn
}
