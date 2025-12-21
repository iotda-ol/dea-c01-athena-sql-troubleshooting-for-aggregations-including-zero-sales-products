# Glue Crawler Module

This module creates and manages AWS Glue Crawlers for automated schema discovery and catalog updates.

## Features

- ✅ Automatic schema discovery for S3, JDBC, and catalog sources
- ✅ Configurable schema change policies
- ✅ Scheduled crawling with cron expressions
- ✅ IAM role creation or bring-your-own
- ✅ Support for multiple data sources
- ✅ Customizable table prefixes and exclusions

## Usage

### Basic S3 Crawler

```hcl
module "product_sales_crawler" {
  source = "./modules/glue-crawler"

  crawler_name  = "product-sales-crawler"
  database_name = module.glue_catalog.database_name

  s3_targets = [
    "s3://my-data-bucket/product_sales/"
  ]

  schedule = "cron(0 2 * * ? *)"  # Daily at 2 AM

  tags = {
    Environment = "production"
    Purpose     = "Sales data discovery"
  }
}
```

### Advanced Multi-Source Crawler

```hcl
module "comprehensive_crawler" {
  source = "./modules/glue-crawler"

  crawler_name        = "multi-source-crawler"
  database_name       = module.glue_catalog.database_name
  crawler_description = "Crawls multiple data sources for analytics"

  # S3 targets
  s3_targets = [
    "s3://data-lake/sales/",
    "s3://data-lake/products/",
    "s3://data-lake/customers/"
  ]

  # Exclude certain patterns
  s3_exclusions = [
    "**/_temporary/**",
    "**/.spark/**",
    "**/_SUCCESS"
  ]

  # Schema change handling
  schema_change_delete_behavior = "DELETE_FROM_DATABASE"
  schema_change_update_behavior = "UPDATE_IN_DATABASE"

  # Incremental crawling
  recrawl_behavior = "CRAWL_NEW_FOLDERS_ONLY"

  # Add prefix to tables
  table_prefix = "sales_"

  # Schedule (hourly)
  schedule = "cron(0 * * * ? *)"

  tags = {
    Environment = "production"
    DataDomain  = "sales"
  }
}
```

### Partitioned Data Crawler

```hcl
module "partitioned_crawler" {
  source = "./modules/glue-crawler"

  crawler_name  = "partitioned-sales-crawler"
  database_name = module.glue_catalog.database_name

  s3_targets = [
    "s3://data-lake/sales-partitioned/"
  ]

  configuration = {
    Version = 1.0
    CrawlerOutput = {
      Partitions = {
        AddOrUpdateBehavior = "InheritFromTable"
      }
    }
  }

  schedule = "cron(0 */6 * * ? *)"  # Every 6 hours

  tags = {
    Environment = "production"
    Partitioned = "true"
  }
}
```

### Using Existing IAM Role

```hcl
module "crawler_with_existing_role" {
  source = "./modules/glue-crawler"

  crawler_name   = "sales-crawler"
  database_name  = "sales_db"
  create_iam_role = false
  iam_role_arn   = aws_iam_role.existing_glue_role.arn

  s3_targets = [
    "s3://my-bucket/data/"
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| crawler_name | Name of the Glue crawler | string | - | yes |
| database_name | Glue database name | string | - | yes |
| crawler_description | Description of crawler | string | "" | no |
| create_iam_role | Create new IAM role | bool | true | no |
| iam_role_arn | Existing IAM role ARN | string | null | no |
| s3_targets | List of S3 paths | list(string) | [] | no |
| s3_exclusions | S3 exclusion patterns | list(string) | [] | no |
| jdbc_targets | JDBC targets | list(object) | [] | no |
| catalog_targets | Catalog targets | list(object) | [] | no |
| schedule | Cron schedule | string | null | no |
| schema_change_delete_behavior | Delete behavior | string | LOG | no |
| schema_change_update_behavior | Update behavior | string | UPDATE_IN_DATABASE | no |
| recrawl_behavior | Recrawl behavior | string | CRAWL_EVERYTHING | no |
| table_prefix | Table name prefix | string | null | no |
| configuration | JSON configuration | any | null | no |
| tags | Resource tags | map(string) | {} | no |

### Schema Change Behaviors

**Delete Behavior:**
- `LOG` - Log the deletion
- `DELETE_FROM_DATABASE` - Remove table from catalog
- `DEPRECATE_IN_DATABASE` - Mark as deprecated

**Update Behavior:**
- `LOG` - Log schema changes
- `UPDATE_IN_DATABASE` - Update table schema

### Recrawl Behavior

- `CRAWL_EVERYTHING` - Crawl all data (default)
- `CRAWL_NEW_FOLDERS_ONLY` - Only crawl new partitions/folders

## Outputs

| Name | Description |
|------|-------------|
| crawler_id | ID of the Glue crawler |
| crawler_arn | ARN of the Glue crawler |
| crawler_name | Name of the Glue crawler |
| iam_role_arn | ARN of the IAM role |
| iam_role_name | Name of the IAM role |

## Cron Schedule Examples

```hcl
# Daily at 2 AM UTC
schedule = "cron(0 2 * * ? *)"

# Every 6 hours
schedule = "cron(0 */6 * * ? *)"

# Hourly
schedule = "cron(0 * * * ? *)"

# Weekly on Sunday at 3 AM
schedule = "cron(0 3 ? * SUN *)"

# Monthly on the 1st at midnight
schedule = "cron(0 0 1 * ? *)"
```

## Common Exclusion Patterns

```hcl
s3_exclusions = [
  "**/_temporary/**",      # Spark temporary files
  "**/.spark/**",          # Spark metadata
  "**/_SUCCESS",           # Success markers
  "**/.DS_Store",          # macOS files
  "**/.*",                 # Hidden files
  "**/*.log",              # Log files
  "**/_metadata",          # Metadata files
]
```

## Best Practices

1. **Scheduling**: Run crawlers during low-usage periods (e.g., 2-4 AM)
2. **Incremental**: Use `CRAWL_NEW_FOLDERS_ONLY` for partitioned data
3. **Exclusions**: Exclude temporary files and metadata to improve performance
4. **Table Prefix**: Use prefixes to organize tables from multiple crawlers
5. **Schema Changes**: Use `UPDATE_IN_DATABASE` for evolving schemas
6. **Monitoring**: Check CloudWatch metrics for crawler success/failure

## Cost Optimization

- Use `CRAWL_NEW_FOLDERS_ONLY` for large datasets
- Schedule less frequently for static data
- Exclude unnecessary files with exclusions
- Monitor DPU usage in CloudWatch

## Troubleshooting

**Crawler fails with permission errors:**
- Ensure IAM role has S3 read permissions
- Check S3 bucket policies

**Tables not updating:**
- Verify `schema_change_update_behavior` is set to `UPDATE_IN_DATABASE`
- Check crawler schedule is active

**Crawler takes too long:**
- Add exclusions for unnecessary files
- Use `CRAWL_NEW_FOLDERS_ONLY` for partitioned data
- Consider splitting into multiple crawlers
