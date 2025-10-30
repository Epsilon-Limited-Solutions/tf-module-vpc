variable "availability_zones" {
  description = "List of availability zones to use for subnets. Minimum 2, recommended 3."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "At least 2 availability zones must be specified."
  }
}

variable "cidr_block" {
  description = "The IPv4 CIDR block for the VPC"
  type        = string

  validation {
    condition     = can(cidrhost(var.cidr_block, 0))
    error_message = "Must be a valid IPv4 CIDR block."
  }
}

variable "create_database_subnets" {
  description = "Whether to create database tier subnets"
  type        = bool
  default     = true
}

variable "create_private_subnets" {
  description = "Whether to create private tier subnets"
  type        = bool
  default     = true
}

variable "create_public_subnets" {
  description = "Whether to create public tier subnets"
  type        = bool
  default     = false
}

variable "database_subnet_cidrs" {
  description = "List of CIDR blocks for database subnets. If empty, will be auto-calculated."
  type        = list(string)
  default     = []
}

variable "enable_dhcp_options" {
  description = "Whether to create and associate custom DHCP options set"
  type        = bool
  default     = false
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in the VPC"
  type        = bool
  default     = true
}

variable "enable_dns_support" {
  description = "Enable DNS support in the VPC"
  type        = bool
  default     = true
}

variable "enable_dynamodb_endpoint" {
  description = "Enable VPC endpoint for DynamoDB"
  type        = bool
  default     = true
}

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs"
  type        = bool
  default     = true
}

variable "enable_ipv6" {
  description = "Enable IPv6 support for the VPC"
  type        = bool
  default     = false
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnet internet access"
  type        = bool
  default     = false
}

variable "enable_s3_endpoint" {
  description = "Enable VPC endpoint for S3"
  type        = bool
  default     = true
}

variable "environment" {
  description = "Environment name (e.g., production, staging, development)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.environment))
    error_message = "Environment must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "flow_logs_destination_type" {
  description = "Type of destination for VPC Flow Logs (cloud-watch-logs or s3)"
  type        = string
  default     = "cloud-watch-logs"

  validation {
    condition     = contains(["cloud-watch-logs", "s3"], var.flow_logs_destination_type)
    error_message = "Flow logs destination type must be 'cloud-watch-logs' or 's3'."
  }
}

variable "flow_logs_kms_key_id" {
  description = "KMS key ID for encrypting flow logs. If not specified, uses default encryption."
  type        = string
  default     = null
}

variable "flow_logs_retention_days" {
  description = "Number of days to retain flow logs in CloudWatch (0 means never expire)"
  type        = number
  default     = 30

  validation {
    condition     = contains([0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.flow_logs_retention_days)
    error_message = "Flow logs retention days must be a valid CloudWatch Logs retention period."
  }
}

variable "flow_logs_s3_bucket_arn" {
  description = "ARN of S3 bucket for VPC Flow Logs when destination type is s3"
  type        = string
  default     = null
}

variable "flow_logs_traffic_type" {
  description = "Type of traffic to capture in flow logs (ACCEPT, REJECT, or ALL)"
  type        = string
  default     = "ALL"

  validation {
    condition     = contains(["ACCEPT", "REJECT", "ALL"], var.flow_logs_traffic_type)
    error_message = "Flow logs traffic type must be ACCEPT, REJECT, or ALL."
  }
}

variable "name" {
  description = "Name to be used on all resources as prefix"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name))
    error_message = "Name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "private_subnet_cidrs" {
  description = "List of CIDR blocks for private subnets. If empty, will be auto-calculated."
  type        = list(string)
  default     = []
}

variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for public subnets. If empty, will be auto-calculated."
  type        = list(string)
  default     = []
}

variable "single_nat_gateway" {
  description = "Use a single NAT Gateway for all private subnets (cost optimization for non-prod)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}

variable "vpc_dhcp_options_domain_name" {
  description = "Domain name for DHCP options set"
  type        = string
  default     = ""
}

variable "vpc_dhcp_options_domain_name_servers" {
  description = "List of name servers for DHCP options set"
  type        = list(string)
  default     = ["AmazonProvidedDNS"]
}

variable "vpc_dhcp_options_netbios_name_servers" {
  description = "List of NetBIOS name servers for DHCP options set"
  type        = list(string)
  default     = []
}

variable "vpc_dhcp_options_netbios_node_type" {
  description = "NetBIOS node type for DHCP options set"
  type        = number
  default     = 2
}

variable "vpc_dhcp_options_ntp_servers" {
  description = "List of NTP servers for DHCP options set"
  type        = list(string)
  default     = []
}
