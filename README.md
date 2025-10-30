# tf-module-vpc

A production-ready Terraform module for creating AWS VPCs with secure, performant, and cost-effective defaults.

## Features

- **Multi-AZ Support**: Deploy across 2 or more availability zones for high availability
- **Three-Tier Subnet Architecture**: Public, private, and database subnet tiers
- **Flexible NAT Strategy**: Multi-AZ NAT Gateways or single NAT for cost optimization
- **VPC Endpoints**: S3 and DynamoDB endpoints to reduce data transfer costs
- **VPC Flow Logs**: CloudWatch or S3 destination with KMS encryption support
- **Security Defaults**:
  - Private subnets by default
  - Restricted default security group
  - Flow logs enabled by default
  - Optional custom DHCP options
- **IPv6 Support**: Optional IPv6 CIDR block assignment
- **Auto-calculated Subnets**: Automatically divides VPC CIDR or use custom CIDRs

## Usage

### Basic Example

```hcl
module "vpc" {
  source = "./tf-module-vpc"

  availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
  cidr_block         = "10.0.0.0/16"
  environment        = "production"
  name               = "my-vpc"

  create_private_subnets = true
  create_public_subnets  = true

  enable_nat_gateway = true
  single_nat_gateway = false

  tags = {
    Owner      = "platform-team"
    CostCenter = "engineering"
  }
}
```

### Production Configuration

```hcl
module "vpc_production" {
  source = "./tf-module-vpc"

  availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
  cidr_block         = "10.0.0.0/16"
  environment        = "production"
  name               = "production-vpc"

  # All subnet tiers
  create_database_subnets = true
  create_private_subnets  = true
  create_public_subnets   = true

  # Multi-AZ NAT for high availability
  enable_nat_gateway = true
  single_nat_gateway = false

  # VPC Endpoints for cost savings
  enable_dynamodb_endpoint = true
  enable_s3_endpoint       = true

  # VPC Flow Logs to CloudWatch
  enable_flow_logs           = true
  flow_logs_destination_type = "cloud-watch-logs"
  flow_logs_kms_key_id       = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
  flow_logs_retention_days   = 30
  flow_logs_traffic_type     = "ALL"

  tags = {
    Owner      = "platform-team"
    CostCenter = "engineering"
    Terraform  = "true"
  }
}
```

### Development Configuration (Cost-Optimized)

```hcl
module "vpc_development" {
  source = "./tf-module-vpc"

  availability_zones = ["us-east-1a", "us-east-1b"]
  cidr_block         = "10.1.0.0/16"
  environment        = "development"
  name               = "dev-vpc"

  # Simplified subnet architecture
  create_database_subnets = false
  create_private_subnets  = true
  create_public_subnets   = true

  # Single NAT Gateway for cost savings
  enable_nat_gateway = true
  single_nat_gateway = true

  # VPC Endpoints
  enable_dynamodb_endpoint = true
  enable_s3_endpoint       = true

  # VPC Flow Logs - reduced retention
  enable_flow_logs           = true
  flow_logs_destination_type = "cloud-watch-logs"
  flow_logs_retention_days   = 7
  flow_logs_traffic_type     = "REJECT"

  tags = {
    Owner      = "dev-team"
    CostCenter = "engineering"
    Terraform  = "true"
  }
}
```

## Subnet CIDR Calculation

The module automatically calculates subnet CIDRs if not explicitly provided:

For a VPC with CIDR `10.0.0.0/16` and 3 availability zones:
- Public subnets: `10.0.0.0/19`, `10.0.32.0/19`, `10.0.64.0/19`
- Private subnets: `10.0.96.0/19`, `10.0.128.0/19`, `10.0.160.0/19`
- Database subnets: `10.0.192.0/19`, `10.0.224.0/19`, `10.1.0.0/19`

To use custom CIDRs, provide the `*_subnet_cidrs` variables:

```hcl
module "vpc" {
  source = "./tf-module-vpc"

  # ... other configuration ...

  public_subnet_cidrs   = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_subnet_cidrs  = ["10.0.11.0/24", "10.0.12.0/24", "10.0.13.0/24"]
  database_subnet_cidrs = ["10.0.21.0/24", "10.0.22.0/24", "10.0.23.0/24"]
}
```

## Cost Optimization

### NAT Gateway Strategy

**Single NAT Gateway** (Development/Non-Production):
```hcl
enable_nat_gateway = true
single_nat_gateway = true
```
- Cost: ~$32-48/month
- Trade-off: No redundancy, single point of failure

**Multi-AZ NAT Gateways** (Production):
```hcl
enable_nat_gateway = true
single_nat_gateway = false
```
- Cost: ~$32-48/month per AZ (3 AZs = ~$96-144/month)
- Benefit: High availability, no single point of failure

### VPC Endpoints

Enable S3 and DynamoDB endpoints to avoid NAT Gateway data processing charges:
```hcl
enable_s3_endpoint       = true
enable_dynamodb_endpoint = true
```
- VPC Gateway endpoints are free
- Saves $0.045/GB of data processed through NAT Gateway

### VPC Flow Logs

**Production**:
```hcl
flow_logs_retention_days = 30
flow_logs_traffic_type   = "ALL"
```

**Development**:
```hcl
flow_logs_retention_days = 7
flow_logs_traffic_type   = "REJECT"
```

## Security Best Practices

1. **Default Security Group**: Automatically restricted with no ingress/egress rules
2. **Private by Default**: Subnets are private unless `create_public_subnets = true`
3. **Flow Logs**: Enabled by default for audit and security monitoring
4. **Encryption**: CloudWatch Logs support KMS encryption via `flow_logs_kms_key_id`
5. **No IGW**: Internet Gateway only created when public subnets are enabled

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | >= 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| availability_zones | List of availability zones (minimum 2) | `list(string)` | n/a | yes |
| cidr_block | IPv4 CIDR block for the VPC | `string` | n/a | yes |
| environment | Environment name (e.g., production, staging, development) | `string` | n/a | yes |
| name | Name prefix for all resources | `string` | n/a | yes |
| create_database_subnets | Whether to create database tier subnets | `bool` | `true` | no |
| create_private_subnets | Whether to create private tier subnets | `bool` | `true` | no |
| create_public_subnets | Whether to create public tier subnets | `bool` | `false` | no |
| enable_nat_gateway | Enable NAT Gateway for private subnet internet access | `bool` | `false` | no |
| single_nat_gateway | Use single NAT Gateway (cost optimization for non-prod) | `bool` | `false` | no |
| enable_s3_endpoint | Enable VPC endpoint for S3 | `bool` | `true` | no |
| enable_dynamodb_endpoint | Enable VPC endpoint for DynamoDB | `bool` | `true` | no |
| enable_flow_logs | Enable VPC Flow Logs | `bool` | `true` | no |
| flow_logs_destination_type | Destination for VPC Flow Logs (cloud-watch-logs or s3) | `string` | `"cloud-watch-logs"` | no |
| flow_logs_retention_days | CloudWatch Logs retention in days | `number` | `30` | no |
| flow_logs_traffic_type | Traffic type to capture (ACCEPT, REJECT, or ALL) | `string` | `"ALL"` | no |
| tags | Map of tags to add to all resources | `map(string)` | `{}` | no |

See [variables.tf](./variables.tf) for complete list of inputs.

## Outputs

| Name | Description |
|------|-------------|
| vpc_id | The ID of the VPC |
| vpc_cidr_block | The CIDR block of the VPC |
| public_subnet_ids | List of public subnet IDs |
| private_subnet_ids | List of private subnet IDs |
| database_subnet_ids | List of database subnet IDs |
| database_subnet_group_name | Name of the database subnet group for RDS |
| nat_gateway_ids | List of NAT Gateway IDs |
| nat_gateway_public_ips | List of NAT Gateway public IPs |

See [outputs.tf](./outputs.tf) for complete list of outputs.

## Examples

See the [examples](./examples) directory for complete usage examples:
- [complete](./examples/complete) - Full production and development VPC configurations

## Module Structure

```
tf-module-vpc/
├── main.tf                 # VPC resource and DHCP options
├── variables.tf            # Input variables
├── outputs.tf              # Output values
├── versions.tf             # Terraform version constraints
├── locals.tf               # Local values and computations
├── subnets.tf              # Subnet resources
├── networking.tf           # IGW, NAT, route tables
├── endpoints.tf            # VPC endpoints (S3, DynamoDB)
├── flow_logs.tf            # VPC Flow Logs configuration
├── security_groups.tf      # Default security group configuration
├── nacls.tf                # Network ACL resources
├── README.md               # This file
└── examples/
    └── complete/           # Complete usage example
        ├── main.tf
        ├── variables.tf
        ├── outputs.tf
        └── README.md
```

## Testing

```bash
# Validate Terraform syntax
terraform fmt -check -recursive
terraform validate

# Security scanning
tfsec .

# Cost estimation
infracost breakdown --path .
```

## License

MIT

## Author

Generated with Claude Code
