# S3 Module

Reusable Terraform module for creating S3 buckets with security best practices.

## Features

- Configurable bucket versioning
- Public access blocking
- Server-side encryption (SSE-S3)
- Custom tagging support

## Usage

```hcl
module "data_bucket" {
  source = "./modules/s3"

  bucket_name         = "my-data-bucket"
  enable_versioning   = true
  enable_encryption   = true
  block_public_access = true

  tags = {
    Environment = "dev"
    Purpose     = "Data storage"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| bucket_name | Name of the S3 bucket | `string` | n/a | yes |
| enable_versioning | Enable versioning for the bucket | `bool` | `false` | no |
| block_public_access | Block all public access to the bucket | `bool` | `true` | no |
| enable_encryption | Enable server-side encryption | `bool` | `true` | no |
| tags | Tags to apply to the bucket | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| bucket_id | ID of the S3 bucket |
| bucket_arn | ARN of the S3 bucket |
| bucket_name | Name of the S3 bucket |
