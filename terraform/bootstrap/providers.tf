# Which Terraform and AWS plugin versions this folder needs.
terraform {
  required_version = ">= 1.10" # 1.10+ supports S3 state locking without DynamoDB

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  # Every resource gets these tags automatically, so it's easy to find (and clean up) later.
  default_tags {
    tags = {
      Project     = "MigrationEnt"
      Environment = "shared"
      ManagedBy   = "Terraform"
    }
  }
}
