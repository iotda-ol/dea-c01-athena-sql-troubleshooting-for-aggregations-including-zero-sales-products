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

# S3 bucket for source data
resource "aws_s3_bucket" "data_bucket" {
  bucket = "${var.project_name}-data-${var.environment}-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "${var.project_name}-data"
    Environment = var.environment
    Purpose     = "Athena SQL troubleshooting demo"
  }
}

# S3 bucket for Athena query results
resource "aws_s3_bucket" "athena_results" {
  bucket = "${var.project_name}-athena-results-${var.environment}-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "${var.project_name}-athena-results"
    Environment = var.environment
    Purpose     = "Athena query results storage"
  }
}

# Enable versioning for data bucket
resource "aws_s3_bucket_versioning" "data_bucket_versioning" {
  bucket = aws_s3_bucket.data_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Block public access for data bucket
resource "aws_s3_bucket_public_access_block" "data_bucket_pab" {
  bucket = aws_s3_bucket.data_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Block public access for Athena results bucket
resource "aws_s3_bucket_public_access_block" "athena_results_pab" {
  bucket = aws_s3_bucket.athena_results.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Glue catalog database
resource "aws_glue_catalog_database" "sales_db" {
  name        = "${var.project_name}_sales_db"
  description = "Database for product sales data troubleshooting example"

  tags = {
    Name        = "${var.project_name}-sales-db"
    Environment = var.environment
  }
}

# Glue catalog table for product sales
resource "aws_glue_catalog_table" "product_sales" {
  name          = "product_sales"
  database_name = aws_glue_catalog_database.sales_db.name
  table_type    = "EXTERNAL_TABLE"

  parameters = {
    "classification" = "csv"
    "skip.header.line.count" = "1"
  }

  storage_descriptor {
    location      = "s3://${aws_s3_bucket.data_bucket.id}/product_sales/"
    input_format  = "org.apache.hadoop.mapred.TextInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat"

    ser_de_info {
      serialization_library = "org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe"
      parameters = {
        "field.delim" = ","
        "serialization.format" = ","
      }
    }

    columns {
      name = "product_id"
      type = "int"
    }

    columns {
      name = "product_name"
      type = "string"
    }

    columns {
      name = "sale_date"
      type = "string"
    }

    columns {
      name = "quantity_sold"
      type = "int"
    }

    columns {
      name = "price"
      type = "decimal(10,2)"
    }
  }
}

# Athena workgroup
resource "aws_athena_workgroup" "troubleshooting_workgroup" {
  name        = "${var.project_name}-workgroup"
  description = "Workgroup for SQL troubleshooting queries"

  configuration {
    enforce_workgroup_configuration    = true
    publish_cloudwatch_metrics_enabled = true

    result_configuration {
      output_location = "s3://${aws_s3_bucket.athena_results.id}/query-results/"

      encryption_configuration {
        encryption_option = "SSE_S3"
      }
    }
  }

  tags = {
    Name        = "${var.project_name}-workgroup"
    Environment = var.environment
  }
}

# Data source for current AWS account ID
data "aws_caller_identity" "current" {}
