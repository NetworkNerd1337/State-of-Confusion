# VPC module — the reference cloud's network, declared in code.
#
# One VPC, two availability zones, public and private subnets, an internet
# gateway, and one web security group. The addressing mirrors the Breaking
# Prod reference network (10.0.0.0/8 family) in a new range, so the CIDR
# math feels familiar and the code is what is new.
#
# Honest limit: in LocalStack these are API records, not a real network.
# The VPC, subnets, and routes exist in state and answer API calls, but
# LocalStack does not route packets between them. The learning here is the
# Terraform — the shapes, the references, the outputs — and those transfer
# unchanged to real AWS.

variable "name_prefix" {
  description = "Prefix for every resource name, for example soc-dev."
  type        = string
}

variable "cidr_block" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones to spread the subnets across."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets, one per availability zone, in the same order."
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for the private subnets, one per availability zone, in the same order."
  type        = list(string)
  default     = ["10.20.11.0/24", "10.20.12.0/24"]
}

resource "aws_vpc" "this" {
  cidr_block           = var.cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name      = "${var.name_prefix}-vpc"
    ManagedBy = "terraform"
  }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name      = "${var.name_prefix}-igw"
    ManagedBy = "terraform"
  }
}

resource "aws_subnet" "public" {
  for_each = {
    for i, cidr in var.public_subnet_cidrs : var.availability_zones[i] => cidr
  }

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value
  availability_zone       = each.key
  map_public_ip_on_launch = true

  tags = {
    Name      = "${var.name_prefix}-public-${each.key}"
    ManagedBy = "terraform"
  }
}

resource "aws_subnet" "private" {
  for_each = {
    for i, cidr in var.private_subnet_cidrs : var.availability_zones[i] => cidr
  }

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value
  availability_zone = each.key

  tags = {
    Name      = "${var.name_prefix}-private-${each.key}"
    ManagedBy = "terraform"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = {
    Name      = "${var.name_prefix}-public-rt"
    ManagedBy = "terraform"
  }
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "web" {
  name        = "${var.name_prefix}-web"
  description = "Allow HTTP and HTTPS in, everything out. Used by the capstone's website bucket pattern."
  vpc_id      = aws_vpc.this.id

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from anywhere"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Everything out"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name      = "${var.name_prefix}-web-sg"
    ManagedBy = "terraform"
  }
}

output "vpc_id" {
  description = "The ID of the VPC."
  value       = aws_vpc.this.id
}

output "vpc_cidr_block" {
  description = "The CIDR block of the VPC."
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = [for s in aws_subnet.public : s.id]
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = [for s in aws_subnet.private : s.id]
}

output "web_security_group_id" {
  description = "ID of the web security group."
  value       = aws_security_group.web.id
}

output "internet_gateway_id" {
  description = "ID of the internet gateway."
  value       = aws_internet_gateway.this.id
}
