variable "name" {
  description = "Name prefix for networking resources"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "availability_zones" {
  description = "Availability Zones for subnet deployment"
  type        = list(string)

  validation {
    condition = (
      length(var.availability_zones) == 2 &&
      length(distinct(var.availability_zones)) == 2
    )
    error_message = "Exactly two distinct Availability Zones are required."
  }
}

variable "subnet_cidrs" {
  description = "CIDR blocks for each subnet tier"

  type = object({
    public = list(string)
    web    = list(string)
    app    = list(string)
    db     = list(string)
  })

  validation {
    condition = alltrue([
      for cidrs in values(var.subnet_cidrs) :
      length(cidrs) == 2
    ])
    error_message = "Each subnet tier requires two CIDR blocks."
  }
}

variable "nat_gateway_mode" {
  description = "NAT deployment mode: none, single or per_az"
  type        = string
  default     = "none"

  validation {
    condition = contains(
      ["none", "single", "per_az"],
      var.nat_gateway_mode
    )
    error_message = "NAT mode must be none, single or per_az."
  }
}

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs"
  type        = bool
  default     = true
}

variable "flow_log_retention_days" {
  description = "CloudWatch Flow Log retention period"
  type        = number
  default     = 7
}

variable "enable_s3_endpoint" {
  description = "Enable S3 Gateway VPC endpoint"
  type        = bool
  default     = true
}
