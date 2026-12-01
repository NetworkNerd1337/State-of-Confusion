output "vpc_id" {
  description = "The ID of the VPC."
  value       = module.network.vpc_id
}

output "website_bucket" {
  description = "Name of the website bucket."
  value       = module.website_bucket.bucket_name
}

output "assets_bucket" {
  description = "Name of the assets bucket."
  value       = module.assets_bucket.bucket_name
}

output "app_table" {
  description = "Name of the DynamoDB table."
  value       = aws_dynamodb_table.app_data.name
}

output "app_role_arn" {
  description = "ARN of the app IAM role."
  value       = aws_iam_role.app.arn
}
