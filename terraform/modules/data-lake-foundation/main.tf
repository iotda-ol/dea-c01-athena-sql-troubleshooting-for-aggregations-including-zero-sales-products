# Data Lake Foundation Module - Complete Athena analytics stack
# This composite module combines S3, Glue, and Athena for a complete data lake

terraform {
  required_version = ">= 1.0"
}

# Local variables
locals {
  common_tags = merge(
    var.tags,
    {
      Module      = "data-lake-foundation"
      ManagedBy   = "Terraform"
      Environment = var.environment
    }
  )
}

# S3 bucket for source data
module "data_bucket" {
  source = "../s3"

  bucket_name         = "${var.project_name}-data-${var.environment}-${var.account_id}"
  enable_versioning   = var.enable_data_versioning
  enable_encryption   = true
  block_public_access = true

  tags = merge(
    local.common_tags,
    {
      Purpose = "Data Lake - Source Data"
      Tier    = "Storage"
    }
  )
}

# S3 bucket for Athena query results
module "results_bucket" {
  source = "../s3"

  bucket_name         = "${var.project_name}-results-${var.environment}-${var.account_id}"
  enable_versioning   = false
  enable_encryption   = true
  block_public_access = true

  tags = merge(
    local.common_tags,
    {
      Purpose = "Data Lake - Query Results"
      Tier    = "Storage"
    }
  )
}

# Optional lifecycle policies for cost optimization
module "results_lifecycle" {
  count  = var.enable_lifecycle_policies ? 1 : 0
  source = "../s3-lifecycle"

  bucket_id = module.results_bucket.bucket_id

  lifecycle_rules = [
    {
      id      = "expire-query-results"
      enabled = true
      transitions = [
        {
          days          = 7
          storage_class = "INTELLIGENT_TIERING"
        }
      ]
      expiration_days = var.results_retention_days
      abort_incomplete_multipart_upload_days = 1
    }
  ]
}

# Glue Data Catalog
module "glue_catalog" {
  source = "../glue"

  database_name        = "${var.project_name}_${var.environment}_db"
  database_description = var.database_description != null ? var.database_description : "Data Lake for ${var.project_name} - ${var.environment}"

  tables = var.glue_tables

  tags = merge(
    local.common_tags,
    {
      Purpose = "Data Lake - Catalog"
      Tier    = "Metadata"
    }
  )
}

# Optional Glue Crawler
module "glue_crawler" {
  count  = var.enable_crawler ? 1 : 0
  source = "../glue-crawler"

  crawler_name  = "${var.project_name}-${var.environment}-crawler"
  database_name = module.glue_catalog.database_name

  s3_targets = [
    "s3://${module.data_bucket.bucket_id}/${var.crawler_path}"
  ]

  s3_exclusions = var.crawler_exclusions
  schedule      = var.crawler_schedule

  schema_change_delete_behavior = "DELETE_FROM_DATABASE"
  schema_change_update_behavior = "UPDATE_IN_DATABASE"
  recrawl_behavior              = var.crawler_incremental ? "CRAWL_NEW_FOLDERS_ONLY" : "CRAWL_EVERYTHING"

  tags = merge(
    local.common_tags,
    {
      Purpose = "Data Lake - Discovery"
      Tier    = "Automation"
    }
  )
}

# Athena Workgroup
module "athena_workgroup" {
  source = "../athena"

  workgroup_name                  = "${var.project_name}-${var.environment}-workgroup"
  workgroup_description           = var.workgroup_description != null ? var.workgroup_description : "Workgroup for ${var.project_name} - ${var.environment}"
  output_location                 = "s3://${module.results_bucket.bucket_id}/query-results/"
  enforce_workgroup_configuration = true
  publish_cloudwatch_metrics      = var.enable_cloudwatch_metrics
  encryption_option               = var.query_results_encryption
  engine_version                  = var.athena_engine_version

  tags = merge(
    local.common_tags,
    {
      Purpose = "Data Lake - Query Engine"
      Tier    = "Compute"
    }
  )
}

# Optional CloudWatch Monitoring
module "cloudwatch_monitoring" {
  count  = var.enable_monitoring ? 1 : 0
  source = "../cloudwatch-athena"

  workgroup_name = module.athena_workgroup.workgroup_name
  dashboard_name = "${var.project_name}-${var.environment}-dashboard"
  aws_region     = var.aws_region

  create_dashboard      = true
  enable_alarms         = var.enable_alarms
  enable_query_logging  = var.enable_query_logging

  data_scanned_threshold_gb        = var.data_scanned_alarm_threshold_gb
  execution_time_threshold_seconds = var.execution_time_alarm_threshold_seconds
  alarm_actions                    = var.alarm_sns_topic_arns

  log_retention_days = var.log_retention_days

  tags = merge(
    local.common_tags,
    {
      Purpose = "Data Lake - Monitoring"
      Tier    = "Observability"
    }
  )
}

# Optional IAM role for users
module "user_role" {
  count  = var.create_user_role ? 1 : 0
  source = "../iam-athena-user"

  role_name = "${var.project_name}-${var.environment}-analyst-role"

  aws_principals     = var.user_role_principals
  service_principals = var.user_role_service_principals
  require_mfa        = var.user_role_require_mfa

  workgroup_arns = [module.athena_workgroup.workgroup_arn]

  s3_data_buckets    = [module.data_bucket.bucket_id]
  s3_results_buckets = [module.results_bucket.bucket_id]

  allow_s3_write_to_data = var.allow_ctas_queries
  allow_glue_access      = true
  allow_cloudwatch_logs  = var.enable_query_logging

  tags = merge(
    local.common_tags,
    {
      Purpose = "Data Lake - Access Control"
      Tier    = "Security"
    }
  )
}
