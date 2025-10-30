# Network ACLs Configuration
#
# By default, AWS creates a default NACL for each VPC that allows all inbound
# and outbound traffic. This is the recommended starting point for most use cases.
#
# Network ACLs are stateless and provide an additional layer of security at the
# subnet level, complementing security groups which operate at the instance level.
#
# Custom NACLs can be implemented here for specific security requirements such as:
# - Blocking specific IP ranges
# - Implementing defense in depth
# - Meeting compliance requirements for network segmentation
# - Rate limiting or DDoS protection at the subnet level
#
# Best Practices:
# - Start with the default NACL (allows all traffic)
# - Use Security Groups as the primary access control mechanism
# - Only implement custom NACLs when you have specific security requirements
# - Remember that NACLs are evaluated before Security Groups
# - Rule numbers should be spaced (e.g., 100, 200, 300) to allow insertions
# - Lower rule numbers are evaluated first
#
# The default NACL configuration (allow all) provides a good balance between
# security and operational simplicity, with Security Groups providing the
# primary access control layer.

# Uncomment and customize the following to implement custom NACLs:

# resource "aws_network_acl" "public" {
#   count  = var.create_public_subnets ? 1 : 0
#   vpc_id = aws_vpc.this.id
#
#   tags = merge(
#     local.common_tags,
#     {
#       Name = "${var.name}-public-nacl"
#     }
#   )
# }
#
# resource "aws_network_acl_rule" "public_ingress" {
#   count          = var.create_public_subnets ? 1 : 0
#   network_acl_id = aws_network_acl.public[0].id
#   rule_number    = 100
#   egress         = false
#   protocol       = -1
#   rule_action    = "allow"
#   cidr_block     = "0.0.0.0/0"
# }
#
# resource "aws_network_acl_rule" "public_egress" {
#   count          = var.create_public_subnets ? 1 : 0
#   network_acl_id = aws_network_acl.public[0].id
#   rule_number    = 100
#   egress         = true
#   protocol       = -1
#   rule_action    = "allow"
#   cidr_block     = "0.0.0.0/0"
# }
