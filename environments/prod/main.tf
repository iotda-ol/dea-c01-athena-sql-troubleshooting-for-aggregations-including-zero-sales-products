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

# SNS topic for alerts
resource "aws_sns_topic" "data_lake_alerts" {
  count = var.enable_monitoring ? 1 : 0
  name  = "${var.project_name}-prod-alerts"

  tags = merge(
    var.tags,
    {
      Environment = "Production"
      Purpose     = "Data Lake Alerts"
    }
  )
}

# Production Data Lake using the foundation module
module "prod_data_lake" {
  source = "../../terraform/modules/data-lake-foundation"

  project_name = var.project_name
  environment  = "prod"
  account_id   = data.aws_caller_identity.current.account_id
  aws_region   = var.aws_region

  # Production settings - High reliability, comprehensive monitoring
  enable_data_versioning    = true  # Enable versioning for data protection
  enable_lifecycle_policies = true
  results_retention_days    = 30    # Longer retention for production

  # Glue configuration
  glue_tables = var.glue_tables

  # Optional crawler for automated schema management
  enable_crawler        = var.enable_crawler
  crawler_path          = var.crawler_path
  crawler_schedule      = var.crawler_schedule
  crawler_incremental   = true  # Use incremental crawling for efficiency
  crawler_exclusions    = var.crawler_exclusions

  # Comprehensive monitoring in production
  enable_cloudwatch_metrics             = true
  enable_monitoring                     = var.enable_monitoring
  enable_alarms                         = var.enable_alarms
  enable_query_logging                  = var.enable_query_logging
  data_scanned_alarm_threshold_gb       = var.data_scanned_alarm_threshold_gb
  execution_time_alarm_threshold_seconds = var.execution_time_alarm_threshold_seconds
  alarm_sns_topic_arns                  = var.enable_monitoring ? [aws_sns_topic.data_lake_alerts[0].arn] : []
  log_retention_days                    = 30  # Longer log retention

  # Athena configuration
  athena_engine_version    = var.athena_engine_version
  query_results_encryption = var.query_results_encryption

  # Strict security for production
  create_user_role       = var.create_user_role
  user_role_principals   = var.user_role_principals
  user_role_require_mfa  = true   # Require MFA in production
  allow_ctas_queries     = false  # Disable CTAS for data integrity

  tags = merge(
    var.tags,
    {
      Environment = "Production"
      CostCenter  = "Analytics"
      Tier        = "Production"
      Compliance  = "Required"
    }
  )
}
