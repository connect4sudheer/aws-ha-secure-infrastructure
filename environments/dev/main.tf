data "aws_region" "current" {}

output "deployment_region" {
  description = "Current deployment region"
  value       = data.aws_region.current.region
}


data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "zone-type"
    values = ["availability-zone"]
  }
}

locals {
  name = "${var.project_name}-${var.environment}"

  availability_zones = slice(
    sort(data.aws_availability_zones.available.names),
    0,
    2
  )
}

module "vpc" {
  source = "../../modules/vpc"

  name               = local.name
  vpc_cidr           = var.vpc_cidr
  availability_zones = local.availability_zones
  subnet_cidrs       = var.subnet_cidrs

  nat_gateway_mode        = var.nat_gateway_mode
  enable_flow_logs        = var.enable_flow_logs
  flow_log_retention_days = 7
  enable_s3_endpoint      = var.enable_s3_endpoint
}
