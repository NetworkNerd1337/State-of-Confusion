# Example values file. Copy it and change the values, or pass your own:
#   terraform apply -var-file="terraform.tfvars"
# Values here are NOT committed anywhere sensitive — there are no secrets
# in this lab. Never put real credentials in a .tfvars file.

environment = "dev"

extra_tags = {
  Owner = "you"
}
