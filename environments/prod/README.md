# Production Environment

This directory contains the Terraform configuration for the **production** environment.

## Features

- ✅ High reliability settings
- ✅ Versioning enabled
- ✅ Long retention (30 days)
- ✅ Comprehensive monitoring
- ✅ CloudWatch alarms
- ✅ MFA required
- ✅ Strict security

## Usage

```bash
cd environments/prod

# Initialize
terraform init

# Plan
terraform plan

# Apply (requires approval)
terraform apply

# Get outputs
terraform output

# Destroy (careful!)
terraform destroy
```

## Configuration

Create `terraform.tfvars`:

```hcl
project_name = "my-project"
aws_region   = "us-east-1"

# Enable monitoring
enable_monitoring    = true
enable_alarms        = true
enable_query_logging = true

# Alarm thresholds
data_scanned_alarm_threshold_gb       = 50
execution_time_alarm_threshold_seconds = 180

# Optional: Enable crawler
enable_crawler   = true
crawler_path     = "raw-data/"
crawler_schedule = "cron(0 2 * * ? *)"

# Optional: Create user role
create_user_role = true
user_role_principals = [
  "arn:aws:iam::123456789012:user/analyst1",
  "arn:aws:iam::123456789012:user/analyst2"
]

# Glue tables
glue_tables = {
  product_sales = {
    location      = "s3://my-bucket/product_sales/"
    input_format  = "org.apache.hadoop.mapred.TextInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat"
    serde_library = "org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe"
    serde_parameters = {
      "field.delim" = ","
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
```

## SNS Alerts

To receive alerts, subscribe to the SNS topic:

```bash
# Get the topic ARN
SNS_ARN=$(terraform output -raw sns_topic_arn)

# Subscribe with email
aws sns subscribe \
  --topic-arn "$SNS_ARN" \
  --protocol email \
  --notification-endpoint your-email@example.com
```

## Security

- ✅ MFA required for role assumption
- ✅ CTAS queries disabled
- ✅ Encryption at rest (SSE-S3)
- ✅ Public access blocked
- ✅ Versioning enabled

## Monitoring

Access the CloudWatch dashboard:

```bash
# Get dashboard ARN
terraform output dashboard_arn
```

Then navigate to CloudWatch in AWS Console.

## Costs

**Estimated monthly cost**: $50-500+
- Higher than dev due to:
  - Versioning
  - Longer retention
  - Monitoring and alarms
  - Query logging
- Actual cost depends on query volume and data scanned

## Best Practices

1. **Review alarms weekly**
2. **Monitor costs in Cost Explorer**
3. **Regularly review CloudWatch dashboard**
4. **Keep Glue tables up to date**
5. **Run crawler on schedule if schema changes**
6. **Review user access quarterly**
7. **Test disaster recovery procedures**
