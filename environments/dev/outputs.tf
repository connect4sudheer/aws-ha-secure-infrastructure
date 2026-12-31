output "vpc_id" {
  value = module.vpc.vpc_id
}

output "availability_zones" {
  value = local.availability_zones
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "web_subnet_ids" {
  value = module.vpc.web_subnet_ids
}

output "app_subnet_ids" {
  value = module.vpc.app_subnet_ids
}

output "db_subnet_ids" {
  value = module.vpc.db_subnet_ids
}

output "nat_gateway_ids" {
  value = module.vpc.nat_gateway_ids
}

output "s3_endpoint_id" {
  value = module.vpc.s3_endpoint_id
}

output "flow_log_group_name" {
  value = module.vpc.flow_log_group_name
}
