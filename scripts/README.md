# Automation Scripts

This directory contains automation scripts for deploying, managing, and cleaning up the Athena SQL troubleshooting infrastructure.

## Available Scripts

### 1. deploy.sh

**Purpose**: Deploy the Terraform infrastructure

**Usage**:
```bash
./scripts/deploy.sh
```

**What it does**:
- Checks for required tools (Terraform, AWS CLI)
- Verifies AWS credentials
- Allows selection between legacy and modular Terraform configuration
- Initializes, plans, and applies Terraform changes
- Displays resource information after deployment

**Prerequisites**:
- Terraform >= 1.0
- AWS CLI configured with credentials
- Appropriate AWS permissions

**Example**:
```bash
cd /path/to/project
./scripts/deploy.sh
# Follow the prompts to select configuration and confirm deployment
```

---

### 2. upload-data.sh

**Purpose**: Upload sample data to the S3 bucket

**Usage**:
```bash
./scripts/upload-data.sh
```

**What it does**:
- Retrieves S3 bucket name from Terraform state
- Uploads `data/product_sales.csv` to the data bucket
- Verifies the upload

**Prerequisites**:
- Infrastructure must be deployed first (`deploy.sh`)
- AWS CLI configured

**Example**:
```bash
./scripts/upload-data.sh
# Output: Data uploaded to s3://bucket-name/product_sales/
```

---

### 3. run-query.sh

**Purpose**: Execute SQL queries in Athena and view results

**Usage**:
```bash
./scripts/run-query.sh
```

**What it does**:
- Lists available example queries
- Allows selection of a query to execute
- Submits query to Athena
- Waits for completion
- Displays results in formatted table (if `jq` is installed)
- Shows query statistics (data scanned, execution time)

**Prerequisites**:
- Infrastructure must be deployed
- Data must be uploaded
- AWS CLI configured
- `jq` (optional, for better formatting)

**Example**:
```bash
./scripts/run-query.sh
# Select a query from the menu
# Review query contents
# Confirm execution
# View results
```

---

### 4. cleanup.sh

**Purpose**: Destroy all Terraform-managed resources

**Usage**:
```bash
./scripts/cleanup.sh
```

**What it does**:
- Warns about destructive operation
- Empties S3 buckets (required before deletion)
- Runs `terraform destroy`
- Removes all infrastructure

**⚠️ WARNING**: This is a destructive operation and cannot be undone!

**Example**:
```bash
./scripts/cleanup.sh
# Type 'yes' to confirm
# All resources will be deleted
```

---

## Workflow

### Complete Workflow

```bash
# 1. Deploy infrastructure
./scripts/deploy.sh

# 2. Upload data
./scripts/upload-data.sh

# 3. Run queries
./scripts/run-query.sh

# 4. When finished, clean up
./scripts/cleanup.sh
```

### Quick Start

```bash
# One-time setup
./scripts/deploy.sh
./scripts/upload-data.sh

# Use as needed
./scripts/run-query.sh

# When done (optional)
./scripts/cleanup.sh
```

---

## Script Features

### Color-Coded Output

All scripts use color-coded output for clarity:
- 🟢 **Green**: Success messages
- 🟡 **Yellow**: Warnings and prompts
- 🔴 **Red**: Errors
- 🔵 **Blue**: Information

### Error Handling

All scripts:
- Check for required tools
- Verify prerequisites
- Use `set -e` to exit on errors
- Provide clear error messages

### Confirmation Prompts

Destructive operations (deploy, cleanup) require explicit confirmation to prevent accidents.

---

## Environment Variables

You can customize behavior with environment variables:

```bash
# Set AWS region
export AWS_DEFAULT_REGION=us-west-2

# Set AWS profile
export AWS_PROFILE=my-profile

# Run scripts
./scripts/deploy.sh
```

---

## Troubleshooting

### Issue: "Terraform not found"

**Solution**: Install Terraform
```bash
# macOS
brew install terraform

# Linux
wget https://releases.hashicorp.com/terraform/1.5.0/terraform_1.5.0_linux_amd64.zip
unzip terraform_1.5.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/
```

### Issue: "AWS credentials not configured"

**Solution**: Configure AWS CLI
```bash
aws configure
# Enter your Access Key ID, Secret Access Key, Region, and output format
```

### Issue: "Bucket not found" when uploading data

**Solution**: Ensure infrastructure is deployed first
```bash
./scripts/deploy.sh
# Then try uploading data again
./scripts/upload-data.sh
```

### Issue: "Query failed" in run-query.sh

**Solution**: 
1. Check that data is uploaded: `aws s3 ls s3://bucket-name/product_sales/`
2. Verify database and table exist in Glue Console
3. Check query syntax in the SQL file

### Issue: "Bucket not empty" during cleanup

**Solution**: The cleanup script handles this automatically, but if it fails:
```bash
# Get bucket name from Terraform
cd terraform
DATA_BUCKET=$(terraform output -raw data_bucket_name)

# Manually empty bucket
aws s3 rm "s3://${DATA_BUCKET}" --recursive

# Try cleanup again
cd ..
./scripts/cleanup.sh
```

---

## Advanced Usage

### Using Custom Queries

With `run-query.sh`:

```bash
./scripts/run-query.sh
# Select "Custom query file"
# Enter path: /path/to/my-query.sql
```

### Running Queries via AWS CLI Directly

```bash
# Get configuration
cd terraform
DATABASE=$(terraform output -raw glue_database_name)
WORKGROUP=$(terraform output -raw athena_workgroup_name)
RESULTS_BUCKET=$(terraform output -raw athena_results_bucket_name)

# Run query
aws athena start-query-execution \
    --query-string "SELECT * FROM product_sales LIMIT 10" \
    --query-execution-context Database="$DATABASE" \
    --result-configuration OutputLocation="s3://${RESULTS_BUCKET}/query-results/" \
    --work-group "$WORKGROUP"
```

### Deploying to Different Regions

```bash
# Set region before deploying
export AWS_DEFAULT_REGION=eu-west-1
./scripts/deploy.sh
```

### Using Different AWS Profiles

```bash
# Use specific AWS profile
export AWS_PROFILE=production
./scripts/deploy.sh
```

---

## Integration with CI/CD

These scripts can be integrated into CI/CD pipelines:

```yaml
# Example GitHub Actions workflow
steps:
  - name: Deploy Infrastructure
    run: ./scripts/deploy.sh
    
  - name: Upload Data
    run: ./scripts/upload-data.sh
    
  - name: Run Tests
    run: ./scripts/run-query.sh
    
  - name: Cleanup
    run: ./scripts/cleanup.sh
    if: always()
```

---

## Best Practices

1. **Always review Terraform plans** before applying
2. **Use version control** for any custom modifications
3. **Test in development** before production deployment
4. **Monitor costs** in AWS Cost Explorer
5. **Clean up resources** when not in use to avoid charges
6. **Back up important data** before running cleanup

---

## Related Documentation

- [Terraform Modules](../terraform/README.md)
- [SQL Query Library](../sql/README.md)
- [Project README](../README.md)

---

## Support

For issues or questions:
1. Check the troubleshooting section above
2. Review AWS CloudWatch logs
3. Check Terraform state: `terraform show`
4. Review Athena query history in AWS Console
