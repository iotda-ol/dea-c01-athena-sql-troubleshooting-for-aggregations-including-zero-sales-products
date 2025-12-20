terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

# Minimal configuration - just the essentials
module "basic_data_lake" {
  source = "../../../terraform/modules/data-lake-foundation"

  project_name = var.project_name
  environment  = "demo"
  account_id   = data.aws_caller_identity.current.account_id
  aws_region   = var.aws_region

  # Use all defaults - no monitoring, no crawler, no IAM role
}
