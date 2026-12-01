# Tests for the VPC module, run with `terraform test`.
#
# These run against mock providers — no LocalStack, no cloud, no state.
# The mock answers API calls with the values below, so the test proves
# the module's logic (the CIDR math, the subnet counts, the outputs)
# without proving anything about the cloud. That split matters: unit
# tests prove your code, applies prove the cloud.

mock_provider "aws" {
  mock_resource "aws_vpc" {
    defaults = {
      id         = "vpc-00000000"
      cidr_block = "10.20.0.0/16"
    }
  }

  mock_resource "aws_internet_gateway" {
    defaults = {
      id = "igw-00000000"
    }
  }

  mock_resource "aws_subnet" {
    defaults = {
      id = "subnet-00000000"
    }
  }

  mock_resource "aws_route_table" {
    defaults = {
      id = "rtb-00000000"
    }
  }

  mock_resource "aws_route_table_association" {
    defaults = {
      id = "rtbassoc-00000000"
    }
  }

  mock_resource "aws_security_group" {
    defaults = {
      id = "sg-00000000"
    }
  }
}

run "vpc_module_outputs" {
  module {
    source = "../../modules/vpc"
  }

  variables {
    name_prefix = "soc-test"
  }

  assert {
    condition     = output.vpc_cidr_block == "10.20.0.0/16"
    error_message = "VPC CIDR should be 10.20.0.0/16, got ${output.vpc_cidr_block}"
  }

  assert {
    condition     = length(output.public_subnet_ids) == 2
    error_message = "Expected two public subnets, one per availability zone"
  }

  assert {
    condition     = length(output.private_subnet_ids) == 2
    error_message = "Expected two private subnets, one per availability zone"
  }
}

run "vpc_module_custom_cidr" {
  module {
    source = "../../modules/vpc"
  }

  variables {
    name_prefix          = "soc-test"
    cidr_block           = "172.16.0.0/16"
    public_subnet_cidrs  = ["172.16.1.0/24", "172.16.2.0/24"]
    private_subnet_cidrs = ["172.16.11.0/24", "172.16.12.0/24"]
  }

  assert {
    condition     = output.vpc_cidr_block == "172.16.0.0/16"
    error_message = "A custom CIDR should flow through to the VPC"
  }
}
