output "vpc_id" {
  description = "The ID of the VPC."
  value       = module.network.vpc_id
}

output "data_bucket_name" {
  description = "Name of the data bucket."
  value       = module.data_bucket.bucket_name
}
