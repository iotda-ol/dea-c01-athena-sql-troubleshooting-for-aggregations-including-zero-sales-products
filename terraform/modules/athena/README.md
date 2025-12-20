# Athena Module

Reusable Terraform module for creating Amazon Athena workgroups with best practices.

## Features

- Configurable workgroup settings
- Query result encryption
- CloudWatch metrics integration
- Engine version selection
- Custom tagging support

## Usage

```hcl
module "athena_workgroup" {
  source = "./modules/athena"

  workgroup_name        = "my-workgroup"
  workgroup_description = "Workgroup for analytics queries"
  output_location       = "s3://my-results-bucket/query-results/"
  
  enforce_workgroup_configuration = true
  publish_cloudwatch_metrics      = true
  encryption_option               = "SSE_S3"

  tags = {
    Environment = "dev"
    Purpose     = "Analytics"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| workgroup_name | Name of the Athena workgroup | `string` | n/a | yes |
| workgroup_description | Description of the Athena workgroup | `string` | `""` | no |
| output_location | S3 location for query results | `string` | n/a | yes |
| enforce_workgroup_configuration | Enforce workgroup configuration settings | `bool` | `true` | no |
| publish_cloudwatch_metrics | Enable CloudWatch metrics for the workgroup | `bool` | `true` | no |
| encryption_option | Encryption option for query results | `string` | `"SSE_S3"` | no |
| kms_key_arn | KMS key ARN for encryption | `string` | `null` | no |
| engine_version | Athena engine version | `string` | `null` | no |
| tags | Tags to apply to the Athena workgroup | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| workgroup_name | Name of the Athena workgroup |
| workgroup_id | ID of the Athena workgroup |
| workgroup_arn | ARN of the Athena workgroup |
