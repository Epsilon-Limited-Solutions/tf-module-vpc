# Data source to get region
data "aws_region" "current" {}

# S3 VPC Endpoint (Gateway type)
resource "aws_vpc_endpoint" "s3" {
  count = var.enable_s3_endpoint ? 1 : 0

  service_name = "com.amazonaws.${data.aws_region.current.name}.s3"
  vpc_id       = aws_vpc.this.id

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-s3-endpoint"
    }
  )
}

# S3 Endpoint Route Table Associations - Private Subnets
resource "aws_vpc_endpoint_route_table_association" "s3_private" {
  count = var.enable_s3_endpoint && var.create_private_subnets ? (var.single_nat_gateway ? 1 : local.az_count) : 0

  route_table_id  = aws_route_table.private[var.single_nat_gateway ? 0 : count.index].id
  vpc_endpoint_id = aws_vpc_endpoint.s3[0].id
}

# S3 Endpoint Route Table Associations - Database Subnets
resource "aws_vpc_endpoint_route_table_association" "s3_database" {
  count = var.enable_s3_endpoint && var.create_database_subnets ? local.az_count : 0

  route_table_id  = aws_route_table.database[count.index].id
  vpc_endpoint_id = aws_vpc_endpoint.s3[0].id
}

# S3 Endpoint Route Table Associations - Public Subnets
resource "aws_vpc_endpoint_route_table_association" "s3_public" {
  count = var.enable_s3_endpoint && var.create_public_subnets ? 1 : 0

  route_table_id  = aws_route_table.public[0].id
  vpc_endpoint_id = aws_vpc_endpoint.s3[0].id
}

# DynamoDB VPC Endpoint (Gateway type)
resource "aws_vpc_endpoint" "dynamodb" {
  count = var.enable_dynamodb_endpoint ? 1 : 0

  service_name = "com.amazonaws.${data.aws_region.current.name}.dynamodb"
  vpc_id       = aws_vpc.this.id

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-dynamodb-endpoint"
    }
  )
}

# DynamoDB Endpoint Route Table Associations - Private Subnets
resource "aws_vpc_endpoint_route_table_association" "dynamodb_private" {
  count = var.enable_dynamodb_endpoint && var.create_private_subnets ? (var.single_nat_gateway ? 1 : local.az_count) : 0

  route_table_id  = aws_route_table.private[var.single_nat_gateway ? 0 : count.index].id
  vpc_endpoint_id = aws_vpc_endpoint.dynamodb[0].id
}

# DynamoDB Endpoint Route Table Associations - Database Subnets
resource "aws_vpc_endpoint_route_table_association" "dynamodb_database" {
  count = var.enable_dynamodb_endpoint && var.create_database_subnets ? local.az_count : 0

  route_table_id  = aws_route_table.database[count.index].id
  vpc_endpoint_id = aws_vpc_endpoint.dynamodb[0].id
}

# DynamoDB Endpoint Route Table Associations - Public Subnets
resource "aws_vpc_endpoint_route_table_association" "dynamodb_public" {
  count = var.enable_dynamodb_endpoint && var.create_public_subnets ? 1 : 0

  route_table_id  = aws_route_table.public[0].id
  vpc_endpoint_id = aws_vpc_endpoint.dynamodb[0].id
}
