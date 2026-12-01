variable "environment" {
  description = "Short name for this environment, used in bucket names and tags."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "extra_tags" {
  description = "Additional tags merged into every bucket. Empty by default; Lab 02 step 4 fills it in."
  type        = map(string)
  default     = {}
}
