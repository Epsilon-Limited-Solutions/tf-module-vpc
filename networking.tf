# Internet Gateway
resource "aws_internet_gateway" "this" {
  count = var.create_public_subnets ? 1 : 0

  vpc_id = aws_vpc.this.id

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-igw"
    }
  )
}

# Elastic IPs for NAT Gateways
resource "aws_eip" "nat" {
  count = local.nat_gateway_count

  domain = "vpc"

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-nat-eip-${count.index + 1}"
    }
  )

  depends_on = [aws_internet_gateway.this]
}

# NAT Gateways
resource "aws_nat_gateway" "this" {
  count = local.nat_gateway_count

  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[var.single_nat_gateway ? 0 : count.index].id

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-nat-${var.availability_zones[var.single_nat_gateway ? 0 : count.index]}"
    }
  )

  depends_on = [aws_internet_gateway.this]
}

# Public Route Table
resource "aws_route_table" "public" {
  count = var.create_public_subnets ? 1 : 0

  vpc_id = aws_vpc.this.id

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-public-rt"
    }
  )
}

# Public Route to Internet Gateway
resource "aws_route" "public_internet_gateway" {
  count = var.create_public_subnets ? 1 : 0

  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this[0].id
  route_table_id         = aws_route_table.public[0].id
}

# Public Subnet Route Table Associations
resource "aws_route_table_association" "public" {
  count = var.create_public_subnets ? local.az_count : 0

  route_table_id = aws_route_table.public[0].id
  subnet_id      = aws_subnet.public[count.index].id
}

# Private Route Tables (one per AZ for multi-AZ NAT, or shared for single NAT)
resource "aws_route_table" "private" {
  count = var.create_private_subnets ? (var.single_nat_gateway ? 1 : local.az_count) : 0

  vpc_id = aws_vpc.this.id

  tags = merge(
    local.common_tags,
    {
      Name = var.single_nat_gateway ? "${var.name}-private-rt" : "${var.name}-private-rt-${var.availability_zones[count.index]}"
    }
  )
}

# Private Route to NAT Gateway
resource "aws_route" "private_nat_gateway" {
  count = var.enable_nat_gateway && var.create_private_subnets ? (var.single_nat_gateway ? 1 : local.az_count) : 0

  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[var.single_nat_gateway ? 0 : count.index].id
  route_table_id         = aws_route_table.private[var.single_nat_gateway ? 0 : count.index].id
}

# Private Subnet Route Table Associations
resource "aws_route_table_association" "private" {
  count = var.create_private_subnets ? local.az_count : 0

  route_table_id = aws_route_table.private[var.single_nat_gateway ? 0 : count.index].id
  subnet_id      = aws_subnet.private[count.index].id
}

# Database Route Tables (one per AZ)
resource "aws_route_table" "database" {
  count = var.create_database_subnets ? local.az_count : 0

  vpc_id = aws_vpc.this.id

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-database-rt-${var.availability_zones[count.index]}"
    }
  )
}

# Database Subnet Route Table Associations
resource "aws_route_table_association" "database" {
  count = var.create_database_subnets ? local.az_count : 0

  route_table_id = aws_route_table.database[count.index].id
  subnet_id      = aws_subnet.database[count.index].id
}
