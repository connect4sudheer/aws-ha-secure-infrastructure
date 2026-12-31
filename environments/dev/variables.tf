variable "project_name" {
  description = "Project name"
  type        = string
  default     = "aws-ha-secure-infra"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
}

variable "subnet_cidrs" {
  description = "Subnet CIDR blocks"

  type = object({
    public = list(string)
    web    = list(string)
    app    = list(string)
    db     = list(string)
  })
}

variable "nat_gateway_mode" {
  description = "NAT Gateway deployment mode"
  type        = string
  default     = "none"
}

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs"
  type        = bool
  default     = true
}

variable "enable_s3_endpoint" {
  description = "Enable S3 Gateway endpoint"
  type        = bool
  default     = true
}
