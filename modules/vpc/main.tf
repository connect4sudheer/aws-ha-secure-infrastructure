locals {
  subnets = merge([
    for tier, cidrs in var.subnet_cidrs : {
      for index, cidr in cidrs :
      "${tier}-${index + 1}" => {
        tier = tier
        cidr = cidr
        az   = var.availability_zones[index]
      }
    }
  ]...)

  nat_subnets = {
    for key, subnet in local.subnets :
    key => subnet
    if subnet.tier == "public" && (
      var.nat_gateway_mode == "per_az" ||
      (
        var.nat_gateway_mode == "single" &&
        key == "public-1"
      )
    )
  }
}

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.name}-vpc"
  }
}


resource "aws_subnet" "this" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.name}-${each.key}"
    Tier = each.value.tier
  }
}


resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.name}-igw"
  }
}


resource "aws_eip" "nat" {
  for_each = local.nat_subnets

  domain = "vpc"

  tags = {
    Name = "${var.name}-nat-eip-${each.key}"
  }
}


resource "aws_nat_gateway" "this" {
  for_each = local.nat_subnets

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.this[each.key].id

  connectivity_type = "public"

  depends_on = [
    aws_internet_gateway.this
  ]

  tags = {
    Name = "${var.name}-nat-${each.key}"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.name}-public-rt"
  }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}


resource "aws_route_table_association" "public" {
  for_each = {
    for key, subnet in local.subnets :
    key => subnet
    if subnet.tier == "public"
  }

  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  for_each = toset(var.availability_zones)

  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.name}-private-${each.key}-rt"
  }
}


resource "aws_route" "private_internet" {
  for_each = {
    for az, rt in aws_route_table.private :
    az => rt
    if var.nat_gateway_mode != "none"
  }

  route_table_id         = each.value.id
  destination_cidr_block = "0.0.0.0/0"

  nat_gateway_id = aws_nat_gateway.this[
    var.nat_gateway_mode == "single"
    ? "public-1"
    : "public-${index(var.availability_zones, each.key) + 1}"
  ].id
}


resource "aws_route_table_association" "private" {
  for_each = {
    for key, subnet in local.subnets :
    key => subnet
    if contains(["web", "app"], subnet.tier)
  }

  subnet_id = aws_subnet.this[each.key].id

  route_table_id = aws_route_table.private[
    each.value.az
  ].id
}


resource "aws_route_table" "database" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.name}-database-rt"
  }
}



resource "aws_route_table_association" "database" {
  for_each = {
    for key, subnet in local.subnets :
    key => subnet
    if subnet.tier == "db"
  }

  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.database.id
}


data "aws_region" "current" {}

resource "aws_vpc_endpoint" "s3" {
  count = var.enable_s3_endpoint ? 1 : 0

  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${data.aws_region.current.region}.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = [
    for rt in aws_route_table.private : rt.id
  ]

  tags = {
    Name = "${var.name}-s3-endpoint"
  }
}


resource "aws_cloudwatch_log_group" "flow_logs" {
  count = var.enable_flow_logs ? 1 : 0

  name              = "/aws/vpc/${var.name}/flow-logs"
  retention_in_days = var.flow_log_retention_days

  tags = {
    Name = "${var.name}-flow-logs"
  }
}


resource "aws_iam_role" "flow_logs" {
  count = var.enable_flow_logs ? 1 : 0

  name = "${var.name}-vpc-flow-logs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}


resource "aws_iam_role_policy" "flow_logs" {
  count = var.enable_flow_logs ? 1 : 0

  name = "${var.name}-flow-logs-policy"
  role = aws_iam_role.flow_logs[0].id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]

        Resource = [
          "${aws_cloudwatch_log_group.flow_logs[0].arn}:*"
        ]
      },
      {
        Effect   = "Allow"
        Action   = ["logs:DescribeLogGroups"]
        Resource = "*"
      }
    ]
  })
}


resource "aws_flow_log" "this" {
  count = var.enable_flow_logs ? 1 : 0

  vpc_id               = aws_vpc.this.id
  traffic_type         = "ALL"
  log_destination_type = "cloud-watch-logs"

  log_destination = aws_cloudwatch_log_group.flow_logs[0].arn
  iam_role_arn    = aws_iam_role.flow_logs[0].arn

  max_aggregation_interval = 60

  depends_on = [
    aws_iam_role_policy.flow_logs
  ]

  tags = {
    Name = "${var.name}-vpc-flow-log"
  }
}



