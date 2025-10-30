# VPC Resource
resource "aws_vpc" "this" {
  assign_generated_ipv6_cidr_block = var.enable_ipv6
  cidr_block                       = var.cidr_block
  enable_dns_hostnames             = var.enable_dns_hostnames
  enable_dns_support               = var.enable_dns_support

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-vpc"
    }
  )
}

# DHCP Options Set
resource "aws_vpc_dhcp_options" "this" {
  count = var.enable_dhcp_options ? 1 : 0

  domain_name          = var.vpc_dhcp_options_domain_name
  domain_name_servers  = var.vpc_dhcp_options_domain_name_servers
  netbios_name_servers = var.vpc_dhcp_options_netbios_name_servers
  netbios_node_type    = var.vpc_dhcp_options_netbios_node_type
  ntp_servers          = var.vpc_dhcp_options_ntp_servers

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-dhcp-options"
    }
  )
}

# DHCP Options Association
resource "aws_vpc_dhcp_options_association" "this" {
  count = var.enable_dhcp_options ? 1 : 0

  dhcp_options_id = aws_vpc_dhcp_options.this[0].id
  vpc_id          = aws_vpc.this.id
}

# Default Security Group - Restrict all traffic
resource "aws_default_security_group" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(
    local.common_tags,
    {
      Name = "${var.name}-default-sg-restricted"
    }
  )
}
