variable "aws_region" {
  description = "AWS region for Terraform backend"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "aws-ha-secure-infra"
}
