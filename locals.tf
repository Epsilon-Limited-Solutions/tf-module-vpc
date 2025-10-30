locals {
  # Calculate the number of availability zones
  az_count = length(var.availability_zones)

  # Auto-calculate subnet CIDRs if not provided
  # Divides VPC CIDR into equal subnets based on number of AZs and subnet tiers
  vpc_cidr_newbits = ceil(log(local.az_count * 3, 2))

  # Public subnets: indices 0 to az_count-1
  calculated_public_subnet_cidrs = [
    for i in range(local.az_count) :
    cidrsubnet(var.cidr_block, local.vpc_cidr_newbits, i)
  ]

  # Private subnets: indices az_count to (2*az_count)-1
  calculated_private_subnet_cidrs = [
    for i in range(local.az_count) :
    cidrsubnet(var.cidr_block, local.vpc_cidr_newbits, i + local.az_count)
  ]

  # Database subnets: indices 2*az_count to (3*az_count)-1
  calculated_database_subnet_cidrs = [
    for i in range(local.az_count) :
    cidrsubnet(var.cidr_block, local.vpc_cidr_newbits, i + (2 * local.az_count))
  ]

  # Use provided CIDRs or calculated ones
  public_subnet_cidrs = length(var.public_subnet_cidrs) > 0 ? var.public_subnet_cidrs : local.calculated_public_subnet_cidrs

  private_subnet_cidrs = length(var.private_subnet_cidrs) > 0 ? var.private_subnet_cidrs : local.calculated_private_subnet_cidrs

  database_subnet_cidrs = length(var.database_subnet_cidrs) > 0 ? var.database_subnet_cidrs : local.calculated_database_subnet_cidrs

  # Determine NAT Gateway count
  nat_gateway_count = var.enable_nat_gateway ? (var.single_nat_gateway ? 1 : local.az_count) : 0

  # Common tags to apply to all resources
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      ManagedBy   = "Terraform"
      Module      = "tf-module-vpc"
      Name        = var.name
    }
  )
}
