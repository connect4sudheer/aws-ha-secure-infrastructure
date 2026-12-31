provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project     = "aws-ha-secure-infra"
      Environment = "dev"
      ManagedBy   = "Terraform"
    }
  }
}
