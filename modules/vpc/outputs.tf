output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.this.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet IDs"

  value = [
    for key, subnet in aws_subnet.this :
    subnet.id
    if local.subnets[key].tier == "public"
  ]
}

output "web_subnet_ids" {
  description = "Private web subnet IDs"

  value = [
    for key, subnet in aws_subnet.this :
    subnet.id
    if local.subnets[key].tier == "web"
  ]
}

output "app_subnet_ids" {
  description = "Private application subnet IDs"

  value = [
    for key, subnet in aws_subnet.this :
    subnet.id
    if local.subnets[key].tier == "app"
  ]
}

output "db_subnet_ids" {
  description = "Isolated database subnet IDs"

  value = [
    for key, subnet in aws_subnet.this :
    subnet.id
    if local.subnets[key].tier == "db"
  ]
}

output "private_route_table_ids" {
  description = "Private route table IDs"

  value = [
    for rt in aws_route_table.private : rt.id
  ]
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs"

  value = [
    for nat in aws_nat_gateway.this : nat.id
  ]
}

output "s3_endpoint_id" {
  description = "S3 Gateway endpoint ID"

  value = try(aws_vpc_endpoint.s3[0].id, null)
}

output "flow_log_group_name" {
  description = "CloudWatch Flow Log Group"

  value = try(
    aws_cloudwatch_log_group.flow_logs[0].name,
    null
  )
}
