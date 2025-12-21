# Data Lake Foundation Module

This is a **composite module** that creates a complete, production-ready data lake infrastructure on AWS using Athena, S3, and Glue.

## Overview

The Data Lake Foundation module is a "batteries-included" solution that combines multiple AWS services into a cohesive data analytics platform. It handles all the complexity of integrating S3, Glue, Athena, CloudWatch, and IAM.

## Features

- ✅ **Complete Data Lake Stack** - S3, Glue, Athena in one module
- ✅ **Cost Optimization** - Automatic lifecycle policies for query results
- ✅ **Automated Discovery** - Optional Glue Crawler for schema detection
- ✅ **Monitoring & Alerts** - CloudWatch dashboards and alarms
- ✅ **Security** - IAM roles with least-privilege access
- ✅ **Encryption** - Data encrypted at rest and in transit
- ✅ **Multi-Environment** - Supports dev, staging, prod configurations
- ✅ **Tagging** - Comprehensive tagging for cost allocation

## Architecture

```
┌─────────────────────────────────────────────────────┐
│          Data Lake Foundation Module                │
├─────────────────────────────────────────────────────┤
│                                                     │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐    │
│  │ S3 Data  │───▶│  Glue    │───▶│  Athena  │    │
│  │  Bucket  │    │ Catalog  │    │ Workgroup│    │
│  └──────────┘    └──────────┘    └──────────┘    │
│       │               │                 │          │
│       ▼               ▼                 ▼          │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐    │
│  │ S3 Results│   │  Glue    │    │CloudWatch│    │
│  │  Bucket  │    │ Crawler  │    │Dashboard │    │
│  └──────────┘    └──────────┘    └──────────┘    │
│       │               │                 │          │
│       └───────────────┴─────────────────┘          │
│                       │                             │
│                  ┌──────────┐                      │
│                  │   IAM    │                      │
│                  │   Role   │                      │
│                  └──────────┘                      │
└─────────────────────────────────────────────────────┘
```

## Usage

### Minimal Configuration

```hcl
data "aws_caller_identity" "current" {}

module "data_lake" {
  source = "./modules/data-lake-foundation"

  project_name = "sales-analytics"
  environment  = "dev"
  account_id   = data.aws_caller_identity.current.account_id
  aws_region   = "us-east-1"

  tags = {
    Team = "Analytics"
  }
}
```

### Production Configuration with Monitoring

```hcl
data "aws_caller_identity" "current" {}

resource "aws_sns_topic" "alerts" {
  name = "data-lake-alerts"
}

module "production_data_lake" {
  source = "./modules/data-lake-foundation"

  project_name = "sales-analytics"
  environment  = "prod"
  account_id   = data.aws_caller_identity.current.account_id
  aws_region   = "us-east-1"

  # Storage optimization
  enable_data_versioning    = true
  enable_lifecycle_policies = true
  results_retention_days    = 30

  # Glue tables (or use crawler)
  glue_tables = {
    product_sales = {
      location      = "s3://sales-analytics-data-prod-${data.aws_caller_identity.current.account_id}/product_sales/"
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
        { name = "product_id", type = "int" },
        { name = "product_name", type = "string" },
        { name = "sale_date", type = "string" },
        { name = "quantity_sold", type = "int" },
        { name = "price", type = "decimal(10,2)" }
      ]
    }
  }

  # Monitoring and alerts
  enable_cloudwatch_metrics             = true
  enable_monitoring                     = true
  enable_alarms                         = true
  enable_query_logging                  = true
  data_scanned_alarm_threshold_gb       = 50
  execution_time_alarm_threshold_seconds = 180
  alarm_sns_topic_arns                  = [aws_sns_topic.alerts.arn]
  log_retention_days                    = 30

  # Athena configuration
  athena_engine_version     = "Athena engine version 3"
  query_results_encryption  = "SSE_S3"

  # IAM role for analysts
  create_user_role         = true
  user_role_principals     = [
    "arn:aws:iam::${data.aws_caller_identity.current.account_id}:user/analyst1",
    "arn:aws:iam::${data.aws_caller_identity.current.account_id}:user/analyst2"
  ]
  user_role_require_mfa    = true
  allow_ctas_queries       = false

  tags = {
    Environment = "Production"
    Team        = "Analytics"
    CostCenter  = "Engineering"
  }
}
```

### With Automated Crawler

```hcl
data "aws_caller_identity" "current" {}

module "data_lake_with_crawler" {
  source = "./modules/data-lake-foundation"

  project_name = "automated-analytics"
  environment  = "dev"
  account_id   = data.aws_caller_identity.current.account_id

  # Enable crawler for automatic schema detection
  enable_crawler        = true
  crawler_path          = "raw-data/"
  crawler_schedule      = "cron(0 2 * * ? *)"  # Daily at 2 AM
  crawler_incremental   = true
  crawler_exclusions    = [
    "**/_temporary/**",
    "**/.spark/**",
    "**/_SUCCESS"
  ]

  # Monitoring
  enable_monitoring     = true
  enable_alarms         = true
  alarm_sns_topic_arns  = [aws_sns_topic.alerts.arn]

  tags = {
    Automation = "enabled"
  }
}
```

### Multi-Environment Setup

```hcl
# Development
module "dev_data_lake" {
  source = "./modules/data-lake-foundation"

  project_name = "analytics"
  environment  = "dev"
  account_id   = data.aws_caller_identity.current.account_id

  enable_monitoring              = false
  enable_alarms                  = false
  results_retention_days         = 7
  allow_ctas_queries             = true  # Allow experimentation

  tags = { Environment = "Development" }
}

# Staging
module "staging_data_lake" {
  source = "./modules/data-lake-foundation"

  project_name = "analytics"
  environment  = "staging"
  account_id   = data.aws_caller_identity.current.account_id

  enable_monitoring              = true
  enable_alarms                  = false
  results_retention_days         = 14

  tags = { Environment = "Staging" }
}

# Production
module "prod_data_lake" {
  source = "./modules/data-lake-foundation"

  project_name = "analytics"
  environment  = "prod"
  account_id   = data.aws_caller_identity.current.account_id

  enable_monitoring              = true
  enable_alarms                  = true
  enable_query_logging           = true
  data_scanned_alarm_threshold_gb = 50
  results_retention_days         = 30
  user_role_require_mfa          = true
  allow_ctas_queries             = false

  tags = { Environment = "Production" }
}
```

## Key Inputs

| Input | Description | Default |
|-------|-------------|---------|
| project_name | Project name | Required |
| environment | Environment (dev/staging/prod) | Required |
| account_id | AWS Account ID | Required |
| enable_monitoring | Enable CloudWatch monitoring | false |
| enable_crawler | Enable Glue Crawler | false |
| create_user_role | Create IAM analyst role | false |
| results_retention_days | Query results retention | 30 |

See [variables.tf](./variables.tf) for complete list.

## Key Outputs

| Output | Description |
|--------|-------------|
| data_bucket_id | Data bucket name |
| results_bucket_id | Results bucket name |
| glue_database_name | Glue database name |
| athena_workgroup_name | Athena workgroup name |
| user_role_arn | IAM role ARN (if created) |
| data_lake_summary | Complete infrastructure summary |

## What Gets Created

### Always Created
1. **S3 Data Bucket** - Source data storage with versioning
2. **S3 Results Bucket** - Query results storage
3. **Glue Database** - Data catalog database
4. **Athena Workgroup** - Query execution environment

### Conditionally Created
5. **Lifecycle Policies** (if `enable_lifecycle_policies = true`)
6. **Glue Crawler** (if `enable_crawler = true`)
7. **CloudWatch Dashboard** (if `enable_monitoring = true`)
8. **CloudWatch Alarms** (if `enable_alarms = true`)
9. **IAM Role** (if `create_user_role = true`)

## Cost Estimates

### Minimal Setup (Dev)
- S3 Storage: $0.023/GB/month
- Athena Queries: $5/TB scanned
- Glue Catalog: First million objects free
- **Est. Monthly**: $10-50

### Production Setup with Monitoring
- S3 Storage: $0.023/GB/month
- Athena Queries: $5/TB scanned
- CloudWatch Dashboard: $3/month
- CloudWatch Alarms: $0.10/alarm/month
- CloudWatch Logs: $0.50/GB ingested
- **Est. Monthly**: $50-500+ (depends on usage)

## Best Practices

1. **Environment Isolation**: Use separate modules for dev/staging/prod
2. **Tagging**: Comprehensive tags for cost allocation
3. **Monitoring**: Enable for staging and prod environments
4. **Lifecycle Policies**: Always enable for cost optimization
5. **IAM**: Use separate roles for different access levels
6. **Crawler**: Use for rapidly changing schemas
7. **Encryption**: Always enabled by default (SSE-S3)

## Migration from Individual Modules

If you're currently using individual S3, Glue, and Athena modules:

```hcl
# Before: Multiple modules
module "data_bucket" { source = "./modules/s3" ... }
module "glue" { source = "./modules/glue" ... }
module "athena" { source = "./modules/athena" ... }

# After: One composite module
module "data_lake" {
  source = "./modules/data-lake-foundation"
  # ... configuration
}
```

Benefits:
- ✅ Simpler configuration
- ✅ Guaranteed compatibility between components
- ✅ Built-in best practices
- ✅ Easier to replicate across environments

## Troubleshooting

**Bucket already exists:**
- Change `project_name` or `environment`
- Bucket names must be globally unique

**Crawler not discovering tables:**
- Check `crawler_path` matches your S3 structure
- Review `crawler_exclusions`
- Verify IAM permissions

**High costs:**
- Enable lifecycle policies
- Reduce `results_retention_days`
- Review `data_scanned_alarm_threshold_gb`

## Related Modules

- [s3](../s3/) - Standalone S3 bucket
- [glue](../glue/) - Standalone Glue catalog
- [athena](../athena/) - Standalone Athena workgroup
- [glue-crawler](../glue-crawler/) - Glue crawler
- [cloudwatch-athena](../cloudwatch-athena/) - Monitoring
- [iam-athena-user](../iam-athena-user/) - IAM roles
