provider "aws" {
  region = var.region
}

# Production VPC with all features enabled
module "vpc" {
  source = "../../"

  availability_zones = var.availability_zones
  cidr_block         = "10.0.0.0/16"
  environment        = "production"
  name               = "production-vpc"

  # Subnet Configuration
  create_database_subnets = true
  create_private_subnets  = true
  create_public_subnets   = true

  # NAT Gateway Configuration - Multi-AZ for production
  enable_nat_gateway = true
  single_nat_gateway = false

  # VPC Endpoints for cost optimization
  enable_dynamodb_endpoint = true
  enable_s3_endpoint       = true

  # VPC Flow Logs
  enable_flow_logs           = true
  flow_logs_destination_type = "cloud-watch-logs"
  flow_logs_retention_days   = 30
  flow_logs_traffic_type     = "ALL"

  # DNS Configuration
  enable_dns_hostnames = true
  enable_dns_support   = true

  # Optional: Custom DHCP options
  enable_dhcp_options = false

  tags = {
    CostCenter = "engineering"
    Owner      = "platform-team"
    Project    = "infrastructure"
    Terraform  = "true"
  }
}

# Example: Non-production VPC with cost optimizations
module "vpc_dev" {
  source = "../../"

  availability_zones = slice(var.availability_zones, 0, 2) # Only use 2 AZs
  cidr_block         = "10.1.0.0/16"
  environment        = "development"
  name               = "development-vpc"

  # Subnet Configuration
  create_database_subnets = false # No separate database tier in dev
  create_private_subnets  = true
  create_public_subnets   = true

  # Single NAT Gateway for cost savings in non-prod
  enable_nat_gateway = true
  single_nat_gateway = true

  # VPC Endpoints
  enable_dynamodb_endpoint = true
  enable_s3_endpoint       = true

  # VPC Flow Logs - reduced retention
  enable_flow_logs           = true
  flow_logs_destination_type = "cloud-watch-logs"
  flow_logs_retention_days   = 7
  flow_logs_traffic_type     = "REJECT" # Only log rejected traffic

  # DNS Configuration
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    CostCenter = "engineering"
    Owner      = "dev-team"
    Project    = "development"
    Terraform  = "true"
  }
}
