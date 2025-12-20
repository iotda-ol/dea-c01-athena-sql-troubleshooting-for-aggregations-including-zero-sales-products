# IAM Athena User Module

This module creates IAM roles and policies for users and applications to access Amazon Athena securely.

## Features

- ✅ Pre-configured IAM role for Athena query execution
- ✅ Least-privilege access policies
- ✅ Support for cross-account access
- ✅ MFA requirement option
- ✅ Glue Data Catalog access
- ✅ S3 data and results bucket permissions
- ✅ CloudWatch Logs integration
- ✅ Customizable with additional policies

## Usage

### Basic Athena User Role

```hcl
module "data_analyst_role" {
  source = "./modules/iam-athena-user"

  role_name = "data-analyst-athena-role"

  # Allow specific users to assume the role
  aws_principals = [
    "arn:aws:iam::123456789012:user/analyst1",
    "arn:aws:iam::123456789012:user/analyst2"
  ]

  # Athena workgroups
  workgroup_arns = [
    module.athena_workgroup.workgroup_arn
  ]

  # S3 buckets
  s3_data_buckets = [
    module.data_bucket.bucket_id
  ]
  s3_results_buckets = [
    module.athena_results_bucket.bucket_id
  ]

  tags = {
    Team = "Analytics"
    Purpose = "Data Analysis"
  }
}
```

### Secure Role with MFA

```hcl
module "secure_analyst_role" {
  source = "./modules/iam-athena-user"

  role_name = "secure-analyst-role"
  
  aws_principals = [
    "arn:aws:iam::123456789012:user/senior-analyst"
  ]

  # Require MFA for role assumption
  require_mfa = true
  
  # Extended session duration (12 hours)
  max_session_duration = 43200

  workgroup_arns = ["*"]
  s3_data_buckets = ["production-data-lake"]
  s3_results_buckets = ["production-athena-results"]

  tags = {
    Security = "High"
    Environment = "Production"
  }
}
```

### Application Service Role

```hcl
module "etl_application_role" {
  source = "./modules/iam-athena-user"

  role_name = "etl-application-athena-role"

  # Allow EC2 and Lambda to assume the role
  service_principals = [
    "ec2.amazonaws.com",
    "lambda.amazonaws.com"
  ]

  workgroup_arns = [module.athena_workgroup.workgroup_arn]
  
  s3_data_buckets = [
    "source-data-bucket",
    "staging-data-bucket"
  ]
  s3_results_buckets = ["athena-query-results"]

  # Allow CTAS queries (write to data buckets)
  allow_s3_write_to_data = true
  
  # Enable CloudWatch logging
  allow_cloudwatch_logs = true

  tags = {
    Application = "ETL-Pipeline"
    Automation = "true"
  }
}
```

### Cross-Account Access

```hcl
module "cross_account_analyst" {
  source = "./modules/iam-athena-user"

  role_name = "cross-account-athena-analyst"

  # Allow users from different account
  aws_principals = [
    "arn:aws:iam::999999999999:root"
  ]

  require_mfa = true

  workgroup_arns = ["*"]
  glue_catalog_arns = [
    "arn:aws:glue:us-east-1:123456789012:catalog",
    "arn:aws:glue:us-east-1:123456789012:database/*"
  ]

  s3_data_buckets = ["shared-analytics-data"]
  s3_results_buckets = ["shared-query-results"]

  tags = {
    Access = "CrossAccount"
    Partner = "DataTeam"
  }
}
```

### Read-Only Analyst

```hcl
module "readonly_analyst" {
  source = "./modules/iam-athena-user"

  role_name = "readonly-analyst-role"

  aws_principals = [
    "arn:aws:iam::123456789012:user/readonly-user"
  ]

  workgroup_arns = [module.athena_workgroup.workgroup_arn]
  
  s3_data_buckets = ["data-lake-production"]
  s3_results_buckets = ["query-results-readonly"]

  # No write access to data buckets
  allow_s3_write_to_data = false
  
  # No CloudWatch Logs access
  allow_cloudwatch_logs = false

  tags = {
    Access = "ReadOnly"
  }
}
```

### Power User with Additional Policies

```hcl
resource "aws_iam_policy" "custom_permissions" {
  name = "custom-athena-permissions"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["athena:CreateNamedQuery", "athena:DeleteNamedQuery"]
        Resource = "*"
      }
    ]
  })
}

module "power_user_role" {
  source = "./modules/iam-athena-user"

  role_name = "power-user-athena-role"

  aws_principals = ["arn:aws:iam::123456789012:user/power-user"]

  workgroup_arns = ["*"]
  s3_data_buckets = ["*"]
  s3_results_buckets = ["*"]
  
  allow_s3_write_to_data = true
  allow_cloudwatch_logs = true

  # Attach custom policy
  additional_policy_arns = [
    aws_iam_policy.custom_permissions.arn
  ]

  tags = {
    Role = "PowerUser"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| create_role | Create IAM role | bool | true | no |
| role_name | Name of IAM role | string | - | yes |
| role_path | IAM role path | string | / | no |
| aws_principals | AWS principals to assume role | list(string) | [] | no |
| service_principals | Service principals to assume role | list(string) | [] | no |
| require_mfa | Require MFA | bool | false | no |
| max_session_duration | Max session duration (sec) | number | 3600 | no |
| workgroup_arns | Athena workgroup ARNs | list(string) | ["*"] | no |
| glue_catalog_arns | Glue catalog ARNs | list(string) | ["*"] | no |
| s3_data_buckets | Data bucket names | list(string) | [] | no |
| s3_results_buckets | Results bucket names | list(string) | [] | no |
| allow_s3_write_to_data | Allow CTAS queries | bool | false | no |
| allow_glue_access | Allow Glue access | bool | true | no |
| allow_cloudwatch_logs | Allow CloudWatch Logs | bool | false | no |
| additional_policy_arns | Additional policies | list(string) | [] | no |
| tags | Resource tags | map(string) | {} | no |

## Outputs

| Name | Description |
|------|-------------|
| role_arn | ARN of the IAM role |
| role_name | Name of the IAM role |
| role_id | ID of the IAM role |
| athena_query_policy_arn | ARN of Athena query policy |
| glue_catalog_policy_arn | ARN of Glue catalog policy |
| s3_access_policy_arn | ARN of S3 access policy |
| cloudwatch_logs_policy_arn | ARN of CloudWatch Logs policy |

## Permissions Granted

### Athena Actions
- `StartQueryExecution` - Execute queries
- `GetQueryExecution` - Get query status
- `GetQueryResults` - Retrieve results
- `StopQueryExecution` - Cancel queries
- `GetWorkGroup` - View workgroup settings
- `ListWorkGroups` - List available workgroups

### Glue Catalog Actions (if enabled)
- `GetDatabase`, `GetDatabases` - View databases
- `GetTable`, `GetTables` - View tables
- `GetPartition`, `GetPartitions` - View partitions

### S3 Actions
**Data Buckets:**
- `GetObject` - Read data
- `ListBucket` - List objects
- `PutObject`, `DeleteObject` - Write (if `allow_s3_write_to_data = true`)

**Results Buckets:**
- Full read/write access for query results

### CloudWatch Logs (if enabled)
- Create log groups and streams
- Write log events

## Best Practices

1. **Least Privilege**: Grant only necessary permissions
2. **MFA**: Enable for production roles
3. **Specific Resources**: Use specific ARNs instead of "*" when possible
4. **Session Duration**: Use shorter durations for sensitive roles
5. **Tagging**: Tag roles for cost allocation and access tracking
6. **Audit**: Regularly review role usage with CloudTrail
7. **Separate Roles**: Different roles for different access levels

## Security Considerations

- Never share role credentials
- Use temporary credentials from STS AssumeRole
- Enable MFA for human users
- Use service principals for applications
- Regularly rotate credentials
- Monitor with CloudTrail and GuardDuty
- Implement IP-based conditions for extra security

## Assuming the Role

### AWS CLI
```bash
aws sts assume-role \
  --role-arn arn:aws:iam::123456789012:role/data-analyst-athena-role \
  --role-session-name analyst-session
```

### With MFA
```bash
aws sts assume-role \
  --role-arn arn:aws:iam::123456789012:role/secure-analyst-role \
  --role-session-name secure-session \
  --serial-number arn:aws:iam::123456789012:mfa/user \
  --token-code 123456
```
