# Development Environment

This directory contains the Terraform configuration for the **development** environment.

## Features

- ✅ Cost-optimized settings
- ✅ No versioning (save costs)
- ✅ Short retention (7 days)
- ✅ No monitoring/alarms
- ✅ Relaxed permissions
- ✅ CTAS queries allowed

## Usage

```bash
cd environments/dev

# Initialize
terraform init

# Plan
terraform plan

# Apply
terraform apply

# Get outputs
terraform output

# Destroy
terraform destroy
```

## Configuration

Edit `terraform.tfvars` to customize:

```hcl
project_name = "my-project"
aws_region   = "us-east-1"

# Optional: Define Glue tables
glue_tables = {
  my_table = {
    location      = "s3://bucket/path/"
    input_format  = "org.apache.hadoop.mapred.TextInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat"
    serde_library = "org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe"
    serde_parameters = {
      "field.delim" = ","
    }
    parameters = {
      "classification" = "csv"
    }
    columns = [
      { name = "id", type = "int" },
      { name = "name", type = "string" }
    ]
  }
}
```

## Costs

**Estimated monthly cost**: $10-30
- Lower than prod due to:
  - No versioning
  - Short retention
  - No monitoring
