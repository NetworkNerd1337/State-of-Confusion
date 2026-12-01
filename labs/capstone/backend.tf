terraform {
  backend "s3" {
    bucket                      = "soc-terraform-state"
    key                         = "soc/capstone/terraform.tfstate"
    region                      = "us-east-1"
    dynamodb_table              = "soc-terraform-locks"
    encrypt                     = true
    use_path_style              = true
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true

    endpoints {
      s3       = "http://localhost:4566"
      dynamodb = "http://localhost:4566"
    }
  }
}
