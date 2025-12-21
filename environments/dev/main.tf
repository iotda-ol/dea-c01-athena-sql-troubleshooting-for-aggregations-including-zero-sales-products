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

# Development Data Lake using the foundation module
module "dev_data_lake" {
  source = "../../terraform/modules/data-lake-foundation"

  project_name = var.project_name
  environment  = "dev"
  account_id   = data.aws_caller_identity.current.account_id
  aws_region   = var.aws_region

  # Development settings - Cost-optimized, less monitoring
  enable_data_versioning    = false  # Save costs in dev
  enable_lifecycle_policies = true
  results_retention_days    = 7      # Short retention for dev

  # Glue configuration
  glue_tables = var.glue_tables

  # No crawler in dev by default (enable if needed)
  enable_crawler = false

  # Minimal monitoring in dev
  enable_cloudwatch_metrics = false
  enable_monitoring         = false
  enable_alarms             = false
  enable_query_logging      = false

  # Athena configuration
  athena_engine_version    = null  # Use default
  query_results_encryption = "SSE_S3"

  # Relaxed permissions for development
  create_user_role       = var.create_user_role
  user_role_principals   = var.user_role_principals
  user_role_require_mfa  = false  # No MFA required in dev
  allow_ctas_queries     = true   # Allow CTAS for experimentation

  tags = merge(
    var.tags,
    {
      Environment = "Development"
      CostCenter  = "Development"
      Tier        = "Non-Production"
    }
  )
}
