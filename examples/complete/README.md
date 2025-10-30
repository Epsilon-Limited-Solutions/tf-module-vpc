# Complete VPC Example

This example demonstrates how to use the `tf-module-vpc` module to create both production and development VPCs with different configurations optimized for their respective environments.

## Features Demonstrated

### Production VPC
- Multi-AZ deployment across 3 availability zones
- Public, private, and database subnet tiers
- Multi-AZ NAT Gateways for high availability
- VPC endpoints for S3 and DynamoDB (cost optimization)
- VPC Flow Logs with 30-day retention
- Full DNS support

### Development VPC
- Cost-optimized configuration for non-production
- 2 availability zones (reduced cost)
- Single NAT Gateway (reduced cost)
- No separate database tier
- VPC Flow Logs with 7-day retention (log only REJECT traffic)
- VPC endpoints for S3 and DynamoDB

## Cost Optimization Strategies

1. **Single NAT Gateway**: Development environment uses a single NAT Gateway instead of one per AZ, reducing monthly costs by ~$64-96 (depending on region)

2. **Fewer AZs**: Development uses 2 AZs instead of 3, reducing subnet and routing overhead

3. **VPC Endpoints**: Both environments use S3 and DynamoDB VPC endpoints to avoid NAT Gateway data processing charges

4. **Reduced Flow Log Retention**: Development logs retained for 7 days vs 30 days in production

5. **Selective Traffic Logging**: Development only logs rejected traffic to reduce CloudWatch costs

## Usage

```bash
# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the configuration
terraform apply

# Destroy resources when done
terraform destroy
```

## Estimated Monthly Costs

### Production VPC
- NAT Gateways (3): ~$96-144/month
- VPC Flow Logs: ~$1-5/month (depending on traffic)
- Total: ~$97-149/month

### Development VPC
- NAT Gateway (1): ~$32-48/month
- VPC Flow Logs: ~$0.25-1/month (reduced retention + REJECT only)
- Total: ~$32-49/month

*Note: Costs vary by region and traffic volume. VPC endpoints for S3/DynamoDB are free.*

## Security Features

1. **Default Security Group Restricted**: The default security group is automatically restricted with no ingress/egress rules
2. **VPC Flow Logs**: Enabled by default for traffic monitoring and security analysis
3. **Private Subnets**: Database tier isolated in private subnets with no internet access
4. **Encrypted Flow Logs**: CloudWatch Logs support KMS encryption (configure via `flow_logs_kms_key_id`)

## Customization

To customize this example for your environment:

1. Update `var.region` and `var.availability_zones` in `variables.tf`
2. Modify CIDR blocks in `main.tf` to match your network design
3. Adjust NAT Gateway strategy based on HA requirements
4. Configure Flow Logs destination and retention based on compliance needs
5. Add custom tags for cost allocation and resource management

## Outputs

This example outputs key information about both VPCs:
- VPC IDs and CIDR blocks
- Subnet IDs for each tier
- NAT Gateway public IPs

Use these outputs to reference the VPC resources in other Terraform configurations.
