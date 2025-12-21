# IAM Athena User Module - IAM roles and policies for Athena access
# This module creates IAM resources for users and applications to access Athena

# IAM role for Athena users
resource "aws_iam_role" "athena_user" {
  count = var.create_role ? 1 : 0
  name  = var.role_name
  path  = var.role_path

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [
        for principal in var.aws_principals : {
          Effect = "Allow"
          Principal = {
            AWS = principal
          }
          Action = "sts:AssumeRole"
          Condition = var.require_mfa ? {
            Bool = {
              "aws:MultiFactorAuthPresent" = "true"
            }
          } : {}
        }
      ],
      [
        for service in var.service_principals : {
          Effect = "Allow"
          Principal = {
            Service = service
          }
          Action = "sts:AssumeRole"
        }
      ]
    )
  })

  max_session_duration = var.max_session_duration

  tags = var.tags
}

# Athena query execution policy
resource "aws_iam_policy" "athena_query" {
  count       = var.create_role ? 1 : 0
  name        = "${var.role_name}-athena-query"
  path        = var.role_path
  description = "Policy for Athena query execution"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "athena:StartQueryExecution",
          "athena:GetQueryExecution",
          "athena:GetQueryResults",
          "athena:StopQueryExecution",
          "athena:GetWorkGroup",
          "athena:ListWorkGroups"
        ]
        Resource = var.workgroup_arns
      },
      {
        Effect = "Allow"
        Action = [
          "athena:ListDataCatalogs",
          "athena:ListDatabases",
          "athena:GetDatabase",
          "athena:ListTableMetadata",
          "athena:GetTableMetadata"
        ]
        Resource = "*"
      }
    ]
  })

  tags = var.tags
}

# Glue catalog access policy
resource "aws_iam_policy" "glue_catalog" {
  count       = var.create_role && var.allow_glue_access ? 1 : 0
  name        = "${var.role_name}-glue-catalog"
  path        = var.role_path
  description = "Policy for Glue Data Catalog access"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "glue:GetDatabase",
          "glue:GetDatabases",
          "glue:GetTable",
          "glue:GetTables",
          "glue:GetPartition",
          "glue:GetPartitions",
          "glue:BatchGetPartition"
        ]
        Resource = var.glue_catalog_arns
      }
    ]
  })

  tags = var.tags
}

# S3 data and results access policy
resource "aws_iam_policy" "s3_access" {
  count       = var.create_role ? 1 : 0
  name        = "${var.role_name}-s3-access"
  path        = var.role_path
  description = "Policy for S3 data and query results access"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [
        {
          Effect = "Allow"
          Action = [
            "s3:GetObject",
            "s3:ListBucket"
          ]
          Resource = flatten([
            for bucket in var.s3_data_buckets : [
              "arn:aws:s3:::${bucket}",
              "arn:aws:s3:::${bucket}/*"
            ]
          ])
        },
        {
          Effect = "Allow"
          Action = [
            "s3:PutObject",
            "s3:GetObject",
            "s3:ListBucket",
            "s3:DeleteObject"
          ]
          Resource = flatten([
            for bucket in var.s3_results_buckets : [
              "arn:aws:s3:::${bucket}",
              "arn:aws:s3:::${bucket}/*"
            ]
          ])
        }
      ],
      var.allow_s3_write_to_data ? [
        {
          Effect = "Allow"
          Action = [
            "s3:PutObject",
            "s3:DeleteObject"
          ]
          Resource = flatten([
            for bucket in var.s3_data_buckets : [
              "arn:aws:s3:::${bucket}/*"
            ]
          ])
        }
      ] : []
    )
  })

  tags = var.tags
}

# CloudWatch Logs policy (for query logging)
resource "aws_iam_policy" "cloudwatch_logs" {
  count       = var.create_role && var.allow_cloudwatch_logs ? 1 : 0
  name        = "${var.role_name}-cloudwatch-logs"
  path        = var.role_path
  description = "Policy for CloudWatch Logs access"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:log-group:/aws/athena/*"
      }
    ]
  })

  tags = var.tags
}

# Attach policies to role
resource "aws_iam_role_policy_attachment" "athena_query" {
  count      = var.create_role ? 1 : 0
  role       = aws_iam_role.athena_user[0].name
  policy_arn = aws_iam_policy.athena_query[0].arn
}

resource "aws_iam_role_policy_attachment" "glue_catalog" {
  count      = var.create_role && var.allow_glue_access ? 1 : 0
  role       = aws_iam_role.athena_user[0].name
  policy_arn = aws_iam_policy.glue_catalog[0].arn
}

resource "aws_iam_role_policy_attachment" "s3_access" {
  count      = var.create_role ? 1 : 0
  role       = aws_iam_role.athena_user[0].name
  policy_arn = aws_iam_policy.s3_access[0].arn
}

resource "aws_iam_role_policy_attachment" "cloudwatch_logs" {
  count      = var.create_role && var.allow_cloudwatch_logs ? 1 : 0
  role       = aws_iam_role.athena_user[0].name
  policy_arn = aws_iam_policy.cloudwatch_logs[0].arn
}

# Optional: Attach additional custom policies
resource "aws_iam_role_policy_attachment" "additional_policies" {
  count      = var.create_role ? length(var.additional_policy_arns) : 0
  role       = aws_iam_role.athena_user[0].name
  policy_arn = var.additional_policy_arns[count.index]
}
