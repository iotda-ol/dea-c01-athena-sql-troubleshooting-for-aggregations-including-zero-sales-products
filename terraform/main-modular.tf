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

# Data source for current AWS account ID
data "aws_caller_identity" "current" {}

# Local variables for common values
locals {
  common_tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# S3 bucket for source data
module "data_bucket" {
  source = "./modules/s3"

  bucket_name         = "${var.project_name}-data-${var.environment}-${data.aws_caller_identity.current.account_id}"
  enable_versioning   = true
  enable_encryption   = true
  block_public_access = true

  tags = merge(
    local.common_tags,
    {
      Purpose = "Athena SQL troubleshooting demo - source data"
    }
  )
}

# S3 bucket for Athena query results
module "athena_results_bucket" {
  source = "./modules/s3"

  bucket_name         = "${var.project_name}-athena-results-${var.environment}-${data.aws_caller_identity.current.account_id}"
  enable_versioning   = false
  enable_encryption   = true
  block_public_access = true

  tags = merge(
    local.common_tags,
    {
      Purpose = "Athena query results storage"
    }
  )
}

# Glue catalog database and tables
module "glue_catalog" {
  source = "./modules/glue"

  database_name        = "${var.project_name}_sales_db"
  database_description = "Database for product sales data troubleshooting example"

  tables = {
    product_sales = {
      location      = "s3://${module.data_bucket.bucket_id}/product_sales/"
      input_format  = "org.apache.hadoop.mapred.TextInputFormat"
      output_format = "org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat"
      serde_library = "org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe"
      serde_parameters = {
        "field.delim"          = ","
        "serialization.format" = ","
      }
      parameters = {
        "classification"         = "csv"
        "skip.header.line.count" = "1"
      }
      columns = [
        {
          name = "product_id"
          type = "int"
        },
        {
          name = "product_name"
          type = "string"
        },
        {
          name = "sale_date"
          type = "string"
        },
        {
          name = "quantity_sold"
          type = "int"
        },
        {
          name = "price"
          type = "decimal(10,2)"
        }
      ]
    }
  }

  tags = merge(
    local.common_tags,
    {
      Purpose = "Sales data catalog"
    }
  )
}

# Athena workgroup
module "athena_workgroup" {
  source = "./modules/athena"

  workgroup_name                  = "${var.project_name}-workgroup"
  workgroup_description           = "Workgroup for SQL troubleshooting queries"
  output_location                 = "s3://${module.athena_results_bucket.bucket_id}/query-results/"
  enforce_workgroup_configuration = true
  publish_cloudwatch_metrics      = true
  encryption_option               = "SSE_S3"

  tags = merge(
    local.common_tags,
    {
      Purpose = "SQL troubleshooting workgroup"
    }
  )
}
