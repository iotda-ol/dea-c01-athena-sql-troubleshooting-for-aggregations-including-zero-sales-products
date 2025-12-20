# Basic Setup Example

This is the simplest possible configuration to get started with the Data Lake Foundation module.

## What Gets Created

- S3 bucket for data
- S3 bucket for query results
- Glue database
- Athena workgroup

## Usage

```bash
# Copy this example
cp -r environments/examples/basic-setup ./my-data-lake
cd my-data-lake

# Create terraform.tfvars
cat > terraform.tfvars <<EOF
project_name = "my-project"
aws_region   = "us-east-1"
EOF

# Deploy
terraform init
terraform apply

# Upload data
aws s3 cp data/my-data.csv s3://$(terraform output -raw data_bucket_name)/my-data/

# Query in Athena console
# Use workgroup: $(terraform output -raw workgroup_name)

# Clean up
terraform destroy
```

## Cost

**~$10-20/month** (minimal usage)
