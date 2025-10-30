# Production VPC Outputs
output "production_vpc_id" {
  description = "The ID of the production VPC"
  value       = module.vpc.vpc_id
}

output "production_vpc_cidr" {
  description = "The CIDR block of the production VPC"
  value       = module.vpc.vpc_cidr_block
}

output "production_public_subnet_ids" {
  description = "List of production public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "production_private_subnet_ids" {
  description = "List of production private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

output "production_database_subnet_ids" {
  description = "List of production database subnet IDs"
  value       = module.vpc.database_subnet_ids
}

output "production_nat_gateway_ips" {
  description = "List of production NAT Gateway public IPs"
  value       = module.vpc.nat_gateway_public_ips
}

# Development VPC Outputs
output "development_vpc_id" {
  description = "The ID of the development VPC"
  value       = module.vpc_dev.vpc_id
}

output "development_vpc_cidr" {
  description = "The CIDR block of the development VPC"
  value       = module.vpc_dev.vpc_cidr_block
}

output "development_public_subnet_ids" {
  description = "List of development public subnet IDs"
  value       = module.vpc_dev.public_subnet_ids
}

output "development_private_subnet_ids" {
  description = "List of development private subnet IDs"
  value       = module.vpc_dev.private_subnet_ids
}

output "development_nat_gateway_ips" {
  description = "List of development NAT Gateway public IPs"
  value       = module.vpc_dev.nat_gateway_public_ips
}
