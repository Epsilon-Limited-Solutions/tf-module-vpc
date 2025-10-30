# Public Subnets
resource "aws_subnet" "public" {
  count = var.create_public_subnets ? local.az_count : 0

  availability_zone       = var.availability_zones[count.index]
  cidr_block              = local.public_subnet_cidrs[count.index]
  map_public_ip_on_launch = true
  vpc_id                  = aws_vpc.this.id

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-public-${var.availability_zones[count.index]}"
      Tier = "public"
    }
  )
}

# Private Subnets
resource "aws_subnet" "private" {
  count = var.create_private_subnets ? local.az_count : 0

  availability_zone       = var.availability_zones[count.index]
  cidr_block              = local.private_subnet_cidrs[count.index]
  map_public_ip_on_launch = false
  vpc_id                  = aws_vpc.this.id

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-private-${var.availability_zones[count.index]}"
      Tier = "private"
    }
  )
}

# Database Subnets
resource "aws_subnet" "database" {
  count = var.create_database_subnets ? local.az_count : 0

  availability_zone       = var.availability_zones[count.index]
  cidr_block              = local.database_subnet_cidrs[count.index]
  map_public_ip_on_launch = false
  vpc_id                  = aws_vpc.this.id

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-database-${var.availability_zones[count.index]}"
      Tier = "database"
    }
  )
}

# Database Subnet Group for RDS
resource "aws_db_subnet_group" "this" {
  count = var.create_database_subnets ? 1 : 0

  name       = "${var.name}-db-subnet-group"
  subnet_ids = aws_subnet.database[*].id

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-db-subnet-group"
    }
  )
}
