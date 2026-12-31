data "aws_region" "current" {}

output "deployment_region" {
  description = "Current deployment region"
  value       = data.aws_region.current.region
}
