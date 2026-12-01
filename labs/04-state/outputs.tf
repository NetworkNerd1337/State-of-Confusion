output "vpc_id" {
  description = "The ID of the VPC."
  value       = module.network.vpc_id
}

output "workspace" {
  description = "The workspace this state belongs to."
  value       = terraform.workspace
}
