# VPC and Networking Architecture

## Objective

Design a secure and highly available network foundation for a 3-tier AWS application across two Availability Zones.

## Architecture

- VPC CIDR: 10.0.0.0/16
- Availability Zones: 2
- Public subnets: 2
- Private web subnets: 2
- Private application subnets: 2
- Isolated database subnets: 2
- Internet Gateway: 1
- Custom route tables: 4

## Implementation

- Developed a reusable Terraform VPC module.
- Automated subnet provisioning using dynamic for_each expressions.
- Implemented public, private and isolated network segmentation.
- Configured environment-specific NAT Gateway deployment.
- Disabled automatic public IP assignment.
- Implemented an S3 Gateway VPC endpoint.
- Configured VPC Flow Logs with CloudWatch integration.
- Configured automatic log retention.

## Design Decisions

### High Availability

The infrastructure spans two Availability Zones. Production NAT Gateways will be deployed independently in each Availability Zone.

### Security

Database subnets have no default internet route. Application and web workloads will be deployed in private subnets.

### Cost Optimization

The VPC module supports three NAT Gateway deployment modes: none, single and per_az.

The S3 Gateway endpoint reduces the need for NAT Gateway data processing for S3 traffic.

### Observability

VPC Flow Logs capture accepted and rejected network traffic for operational troubleshooting.

## Validation

- [ ] VPC provisioning
- [ ] Eight subnets across two Availability Zones
- [ ] Internet Gateway configuration
- [ ] Route table configuration
- [ ] Subnet associations
- [ ] Database subnet isolation
- [ ] S3 Gateway endpoint
- [ ] VPC Flow Logs
- [ ] NAT Gateway configuration plans
- [ ] Terraform idempotency

## Pending Tests

- Private EC2 internet connectivity through NAT Gateway.
- S3 connectivity through Gateway endpoint.
- Cross-tier communication using security groups.
- Availability Zone failure simulation.
