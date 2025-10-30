# Security Groups Configuration
#
# The default security group is configured in main.tf to deny all traffic
# as a security best practice. This prevents accidental use of the default
# security group with permissive rules.
#
# Application-specific security groups should be created outside this module
# or by using a dedicated security group module (tf-module-security-groups).
#
# Security Best Practices:
# - Never use the default security group
# - Create dedicated security groups for each application tier
# - Follow principle of least privilege for ingress/egress rules
# - Always provide descriptions for all rules
# - Use security group references instead of CIDR blocks when possible
# - Enable VPC Flow Logs to monitor traffic patterns

# Note: The aws_default_security_group resource in main.tf automatically
# restricts the default security group by removing all ingress and egress rules.
