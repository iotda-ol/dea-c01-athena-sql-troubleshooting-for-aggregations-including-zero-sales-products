# Glue Crawler Module - Automated schema discovery and catalog updates
# This module creates AWS Glue Crawlers for automatic table schema detection

resource "aws_iam_role" "crawler_role" {
  count = var.create_iam_role ? 1 : 0
  name  = "${var.crawler_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "glue.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "glue_service" {
  count      = var.create_iam_role ? 1 : 0
  role       = aws_iam_role.crawler_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

resource "aws_iam_role_policy" "s3_access" {
  count = var.create_iam_role ? 1 : 0
  name  = "${var.crawler_name}-s3-access"
  role  = aws_iam_role.crawler_role[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          for path in var.s3_targets : "arn:aws:s3:::${trimprefix(path, "s3://")}"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
        ]
        Resource = [
          for path in var.s3_targets : "arn:aws:s3:::${trimprefix(path, "s3://")}/*"
        ]
      }
    ]
  })
}

resource "aws_glue_crawler" "crawler" {
  database_name = var.database_name
  name          = var.crawler_name
  role          = var.create_iam_role ? aws_iam_role.crawler_role[0].arn : var.iam_role_arn
  description   = var.crawler_description

  dynamic "s3_target" {
    for_each = var.s3_targets
    content {
      path = s3_target.value
      exclusions = var.s3_exclusions
    }
  }

  dynamic "jdbc_target" {
    for_each = var.jdbc_targets
    content {
      connection_name = jdbc_target.value.connection_name
      path            = jdbc_target.value.path
      exclusions      = jdbc_target.value.exclusions
    }
  }

  dynamic "catalog_target" {
    for_each = var.catalog_targets
    content {
      database_name = catalog_target.value.database_name
      tables        = catalog_target.value.tables
    }
  }

  schema_change_policy {
    delete_behavior = var.schema_change_delete_behavior
    update_behavior = var.schema_change_update_behavior
  }

  recrawl_policy {
    recrawl_behavior = var.recrawl_behavior
  }

  configuration = var.configuration != null ? jsonencode(var.configuration) : null

  schedule = var.schedule

  table_prefix = var.table_prefix

  tags = var.tags
}
