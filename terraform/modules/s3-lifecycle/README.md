# S3 Lifecycle Module

This module manages S3 bucket lifecycle policies for cost optimization and data retention compliance.

## Features

- ✅ Transition to cheaper storage classes (IA, Glacier, Deep Archive)
- ✅ Automatic expiration of old objects
- ✅ Noncurrent version management
- ✅ Abort incomplete multipart uploads
- ✅ Prefix and tag-based filtering
- ✅ Customizable rules with validation

## Usage

### Basic Example - Transition to Glacier

```hcl
module "s3_lifecycle" {
  source    = "./modules/s3-lifecycle"
  bucket_id = module.data_bucket.bucket_id

  lifecycle_rules = [
    {
      id      = "archive-old-data"
      enabled = true
      prefix  = "archive/"
      transitions = [
        {
          days          = 90
          storage_class = "GLACIER"
        }
      ]
      expiration_days = 365
    }
  ]
}
```

### Advanced Example - Multiple Rules with Versioning

```hcl
module "s3_lifecycle" {
  source    = "./modules/s3-lifecycle"
  bucket_id = module.data_bucket.bucket_id

  lifecycle_rules = [
    {
      id      = "transition-query-results"
      enabled = true
      prefix  = "query-results/"
      transitions = [
        {
          days          = 30
          storage_class = "STANDARD_IA"
        },
        {
          days          = 90
          storage_class = "GLACIER_IR"
        }
      ]
      expiration_days = 180
      abort_incomplete_multipart_upload_days = 7
    },
    {
      id      = "cleanup-old-versions"
      enabled = true
      noncurrent_version_transitions = [
        {
          days          = 30
          storage_class = "STANDARD_IA"
        }
      ]
      noncurrent_version_expiration_days = 90
    }
  ]
}
```

### Cost Optimization Example

```hcl
module "athena_results_lifecycle" {
  source    = "./modules/s3-lifecycle"
  bucket_id = module.athena_results_bucket.bucket_id

  lifecycle_rules = [
    {
      id      = "optimize-query-results"
      enabled = true
      transitions = [
        {
          days          = 7
          storage_class = "INTELLIGENT_TIERING"
        }
      ]
      expiration_days = 30
      abort_incomplete_multipart_upload_days = 1
    }
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| bucket_id | ID of the S3 bucket | string | - | yes |
| lifecycle_rules | List of lifecycle rules | list(object) | [] | no |

### Lifecycle Rule Object

| Field | Description | Type | Required |
|-------|-------------|------|----------|
| id | Unique identifier for the rule | string | yes |
| enabled | Whether the rule is enabled | bool | yes |
| prefix | Object key prefix filter | string | no |
| tags | Tag filters | map(string) | no |
| transitions | List of storage class transitions | list(object) | no |
| expiration_days | Days until object expiration | number | no |
| noncurrent_version_transitions | Noncurrent version transitions | list(object) | no |
| noncurrent_version_expiration_days | Noncurrent version expiration | number | no |
| abort_incomplete_multipart_upload_days | Cleanup incomplete uploads | number | no |

### Storage Classes

- `STANDARD_IA` - Infrequent Access (cheaper storage, retrieval fees)
- `ONEZONE_IA` - One Zone Infrequent Access (single AZ)
- `INTELLIGENT_TIERING` - Automatic tiering based on access patterns
- `GLACIER_IR` - Glacier Instant Retrieval
- `GLACIER` - Glacier Flexible Retrieval (3-5 hours)
- `DEEP_ARCHIVE` - Glacier Deep Archive (12 hours, lowest cost)

## Outputs

| Name | Description |
|------|-------------|
| lifecycle_configuration_id | ID of the lifecycle configuration |
| bucket_id | ID of the bucket with lifecycle rules |

## Best Practices

1. **Query Results**: Expire after 30-90 days, use INTELLIGENT_TIERING
2. **Source Data**: Archive to GLACIER after 90 days if not actively queried
3. **Logs**: Transition to GLACIER_IR after 30 days, expire after 1 year
4. **Temporary Data**: Expire after 7 days
5. **Noncurrent Versions**: Delete after 30-90 days to reduce costs

## Cost Savings Examples

- Athena query results → 30-day expiration: **~95% cost reduction**
- Old data → Glacier transition: **~80% storage cost reduction**
- Deep Archive for compliance data: **~95% storage cost reduction**
