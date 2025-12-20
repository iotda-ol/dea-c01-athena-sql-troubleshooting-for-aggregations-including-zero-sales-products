# Migration Guide

This guide helps existing users migrate to the new modular structure.

## What's Changed?

### ✅ New Structure (Backward Compatible)

The repository has been reorganized for maximum modularity and reusability while maintaining **full backward compatibility** with existing usage.

#### New Directories

1. **`terraform/`** - Modular Terraform infrastructure
   - `modules/s3/` - Reusable S3 bucket module
   - `modules/glue/` - Reusable Glue catalog module
   - `modules/athena/` - Reusable Athena workgroup module
   - `main-modular.tf` - New modular configuration
   - `outputs-modular.tf` - Modular outputs

2. **`sql/`** - Organized SQL query library
   - `examples/` - Example queries (copies from `queries/`)
   - `templates/` - Reusable query templates
   - `common/` - Common SQL patterns and functions

3. **`scripts/`** - Automation scripts
   - `deploy.sh` - Automated deployment
   - `upload-data.sh` - Data upload automation
   - `run-query.sh` - Query execution helper
   - `cleanup.sh` - Resource cleanup

#### Legacy Files (Still Supported)

These files remain for backward compatibility:
- Root-level `main.tf`, `variables.tf`, `outputs.tf`
- `queries/` directory with SQL files

## Migration Options

### Option 1: Continue Using Legacy Structure (No Changes Required)

If you're happy with the current setup, **no action is needed**. All existing functionality continues to work:

```bash
# Your existing workflow still works
terraform init
terraform plan
terraform apply

# Queries are still in queries/ directory
cat queries/02_correct_query.sql
```

### Option 2: Adopt New Automation Scripts (Recommended)

Start using the new scripts for easier workflow:

```bash
# Instead of manual terraform commands
./scripts/deploy.sh

# Instead of manual data upload
./scripts/upload-data.sh

# New: Execute queries from command line
./scripts/run-query.sh

# Instead of manual terraform destroy
./scripts/cleanup.sh
```

**Benefits**:
- Automatic validation of prerequisites
- Guided prompts for configuration
- Error handling and recovery
- Formatted query results

### Option 3: Migrate to Modular Infrastructure (Advanced)

Adopt the modular Terraform structure for better organization:

#### Step 1: Backup Current State

```bash
# Backup your current Terraform state
cp terraform.tfstate terraform.tfstate.backup
cp terraform.tfstate.lock.info terraform.tfstate.lock.info.backup 2>/dev/null || true
```

#### Step 2: Move to Terraform Directory

```bash
# Your state is at the root
# Option A: Move state to terraform/ directory
mv terraform.tfstate terraform/
mv terraform.tfstate.lock.info terraform/ 2>/dev/null || true

# Option B: Use -chdir flag
terraform -chdir=terraform init
```

#### Step 3: Switch to Modular Configuration

```bash
cd terraform

# Backup original files
mv main.tf main-legacy.tf
mv outputs.tf outputs-legacy.tf

# Use modular configuration
cp main-modular.tf main.tf
cp outputs-modular.tf outputs.tf

# Initialize
terraform init

# Plan to see changes
terraform plan
```

#### Step 4: State Migration (if needed)

If you have existing resources, you may need to migrate state:

```bash
# Import existing resources into modules
# Example for S3 bucket
terraform import 'module.data_bucket.aws_s3_bucket.bucket' your-existing-bucket-name

# Or use terraform state mv
terraform state mv aws_s3_bucket.data_bucket 'module.data_bucket.aws_s3_bucket.bucket'
```

**Note**: State migration can be complex. Consider testing in a dev environment first.

### Option 4: Fresh Start (Clean Slate)

If you don't have critical data or want to start fresh:

```bash
# Destroy old infrastructure
terraform destroy

# Use new modular structure
./scripts/deploy.sh
# Select option 2 for modular configuration

./scripts/upload-data.sh
```

## New Features Guide

### 1. Using SQL Templates

The new SQL templates provide starting points for common queries:

```bash
# Copy a template
cp sql/templates/sales_aggregation_template.sql my_analysis.sql

# Edit to replace placeholders
# {database_name} → your_database
# {table_name} → your_table
# {start_date} → 2024-01-01
# {end_date} → 2024-12-31

# Run with the script
./scripts/run-query.sh
# Select "Custom query file"
# Enter path: my_analysis.sql
```

### 2. Using Common SQL Patterns

Reference the pattern library for best practices:

```bash
# View common aggregation patterns
cat sql/common/aggregation_patterns.sql

# View common functions and techniques
cat sql/common/functions.sql

# Copy patterns into your queries as needed
```

### 3. Using Terraform Modules

Reuse the modules in your own projects:

```hcl
# In your own Terraform configuration
module "my_data_bucket" {
  source = "github.com/iotda-ol/dea-c01-athena-sql-troubleshooting-for-aggregations-including-zero-sales-products//terraform/modules/s3"

  bucket_name         = "my-custom-bucket"
  enable_versioning   = true
  enable_encryption   = true
  block_public_access = true

  tags = {
    Environment = "production"
    Team        = "analytics"
  }
}
```

## Troubleshooting Migration

### Issue: Terraform state conflicts

**Solution**: If you get state conflicts after moving files:

```bash
# Check state location
terraform state list

# If empty, your state file might be in the wrong location
# Move it to terraform/ directory
mv terraform.tfstate terraform/

# Or specify state location
terraform plan -state=../terraform.tfstate
```

### Issue: Module not found

**Solution**: Ensure you're in the right directory:

```bash
# If using modular config, run from terraform/ directory
cd terraform
terraform init
terraform plan
```

### Issue: Can't find queries

**Solution**: Queries are now in two locations:

- Legacy: `queries/` directory (original location)
- New: `sql/examples/` directory (organized structure)

Both contain the same files for backward compatibility.

### Issue: Scripts not executable

**Solution**: Add execute permissions:

```bash
chmod +x scripts/*.sh
```

## Benefits of Migration

### To Modular Terraform

- **Reusability**: Use modules across multiple projects
- **Maintainability**: Changes in one place affect all instances
- **Testing**: Test modules independently
- **Documentation**: Each module has its own README

### To SQL Library

- **Organization**: Clear separation of examples, templates, and patterns
- **Reusability**: Templates for common query scenarios
- **Learning**: Pattern library with best practices
- **Discovery**: Easier to find relevant queries

### To Automation Scripts

- **Speed**: One command instead of multiple steps
- **Safety**: Validation before destructive operations
- **Consistency**: Same workflow across environments
- **Error Handling**: Automatic checks and clear error messages

## Rollback Plan

If you encounter issues, you can easily rollback:

### Rollback to Legacy Terraform

```bash
cd terraform
mv main.tf main-modular-backup.tf
mv main-legacy.tf main.tf
mv outputs.tf outputs-modular-backup.tf
mv outputs-legacy.tf outputs.tf

terraform plan
# Verify plan shows no changes
```

### Stop Using Scripts

Simply go back to manual commands:

```bash
# Instead of ./scripts/deploy.sh
cd terraform  # or root if you haven't moved
terraform init
terraform apply

# Instead of ./scripts/upload-data.sh
DATA_BUCKET=$(terraform output -raw data_bucket_name)
aws s3 cp ../data/product_sales.csv s3://${DATA_BUCKET}/product_sales/
```

## Getting Help

If you need assistance:

1. Check the documentation:
   - [terraform/README.md](terraform/README.md)
   - [sql/README.md](sql/README.md)
   - [scripts/README.md](scripts/README.md)

2. Review examples in `sql/examples/`

3. Open an issue on GitHub with:
   - What you're trying to do
   - What error you encountered
   - Your current directory structure

## Summary

The new structure is designed to be:

- ✅ **Backward compatible** - existing usage continues to work
- ✅ **Optional** - adopt new features at your own pace
- ✅ **Modular** - reuse components across projects
- ✅ **Well-documented** - each component has its own README
- ✅ **Production-ready** - follows AWS and Terraform best practices

Take your time migrating, and don't hesitate to ask questions!
