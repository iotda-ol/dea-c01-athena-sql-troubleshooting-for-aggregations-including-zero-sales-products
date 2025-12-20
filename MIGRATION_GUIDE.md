# Migration Guide: Legacy to Modular Structure

This guide helps you migrate from the legacy root-level Terraform configuration to the new modular structure with environment-specific deployments.

## Overview of Changes

### Old Structure (Legacy)
```
.
├── main.tf              # All resources in one file
├── variables.tf         # Root-level variables
├── outputs.tf           # Root-level outputs
└── terraform/
    ├── main.tf          # Duplicate monolithic config
    └── modules/         # Basic modules (S3, Glue, Athena)
```

### New Structure (Modular)
```
.
├── terraform/
│   └── modules/
│       ├── s3/                  # Core module
│       ├── glue/                # Core module
│       ├── athena/              # Core module
│       ├── s3-lifecycle/        # NEW: Cost optimization
│       ├── cloudwatch-athena/   # NEW: Monitoring
│       ├── glue-crawler/        # NEW: Automation
│       ├── iam-athena-user/     # NEW: Security
│       └── data-lake-foundation/# NEW: Complete stack
└── environments/
    ├── dev/             # Dev environment config
    ├── prod/            # Prod environment config
    └── examples/        # Example configurations
```

## Benefits of Migration

✅ **Environment Isolation** - Separate configs for dev/staging/prod  
✅ **Reusable Modules** - 8 production-ready modules  
✅ **Cost Optimization** - Lifecycle policies, tiered storage  
✅ **Better Security** - IAM module with least-privilege  
✅ **Monitoring** - Built-in CloudWatch dashboards and alarms  
✅ **Automation** - Glue Crawler for schema discovery  
✅ **Easier Management** - Composite module for quick setup  
✅ **Better Documentation** - Comprehensive READMEs for each module  

## Migration Paths

### Path 1: Quick Migration (Recommended)

**Best for**: Teams wanting to adopt the new structure quickly.

```bash
# 1. Keep legacy deployment running (don't destroy yet)

# 2. Deploy new structure to different environment
cd environments/dev
terraform init

# 3. Update configuration
cat > terraform.tfvars <<EOF
project_name = "my-project-v2"  # Different name to avoid conflicts
aws_region   = "us-east-1"
EOF

# 4. Deploy
terraform apply

# 5. Migrate data
# Copy data from old buckets to new buckets
aws s3 sync s3://old-bucket s3://new-bucket

# 6. Test thoroughly

# 7. When ready, destroy legacy infrastructure
cd ../../terraform  # or root directory
terraform destroy
```

### Path 2: In-Place Migration (Advanced)

**Best for**: Teams wanting to preserve existing resources.

**⚠️ Warning**: This involves Terraform state manipulation. Backup state first!

```bash
# 1. Backup current state
cp terraform.tfstate terraform.tfstate.backup

# 2. Import existing resources into new module structure
# This is complex and resource-specific

# Example for S3 bucket:
cd environments/prod
terraform init
terraform import 'module.prod_data_lake.module.data_bucket.aws_s3_bucket.bucket' existing-bucket-name

# 3. Continue for each resource (Glue DB, Athena workgroup, etc.)

# 4. Once all resources imported, verify
terraform plan  # Should show no changes

# 5. Remove old state
cd ../../terraform
terraform state rm aws_s3_bucket.data_bucket  # Repeat for all resources
```

### Path 3: Gradual Migration

**Best for**: Large deployments wanting to minimize risk.

```bash
# Phase 1: Use new modules alongside legacy
# - Deploy new monitoring module
# - Deploy new IAM module
# - Keep existing S3/Glue/Athena

# Phase 2: Migrate non-critical resources
# - Dev environment first
# - Staging environment second

# Phase 3: Final production migration
# - Choose weekend/low-traffic period
# - Execute migration
# - Validate thoroughly
```

## Migration Checklist

### Pre-Migration

- [ ] Read this guide completely
- [ ] Backup all Terraform state files
- [ ] Document current resource names and ARNs
- [ ] Export current Terraform outputs
- [ ] Take note of any custom configurations
- [ ] Ensure you have AWS permissions to create resources
- [ ] Plan for data migration if needed

### During Migration

- [ ] Deploy new infrastructure
- [ ] Verify all resources created successfully
- [ ] Test Athena queries work
- [ ] Verify data access permissions
- [ ] Check monitoring dashboards (if enabled)
- [ ] Test IAM role assumption (if created)

### Post-Migration

- [ ] Update documentation with new resource names
- [ ] Update CI/CD pipelines if automated
- [ ] Update application configurations
- [ ] Train team on new structure
- [ ] Destroy legacy resources (after verification)
- [ ] Update cost allocation tags

## Configuration Mapping

### Legacy → New (Dev Environment)

**Legacy `main.tf`:**
```hcl
resource "aws_s3_bucket" "data_bucket" {
  bucket = "my-data-bucket"
}

resource "aws_glue_catalog_database" "sales_db" {
  name = "sales_db"
}

resource "aws_athena_workgroup" "workgroup" {
  name = "my-workgroup"
}
```

**New `environments/dev/main.tf`:**
```hcl
module "dev_data_lake" {
  source = "../../terraform/modules/data-lake-foundation"
  
  project_name = "my-project"
  environment  = "dev"
  account_id   = data.aws_caller_identity.current.account_id
  
  # All resources created automatically
}
```

### Adding New Features

With the new modular structure, adding features is easy:

**Enable Monitoring:**
```hcl
module "dev_data_lake" {
  # ... existing config ...
  
  enable_monitoring = true
  enable_alarms     = true
}
```

**Enable Crawler:**
```hcl
module "dev_data_lake" {
  # ... existing config ...
  
  enable_crawler   = true
  crawler_path     = "raw-data/"
  crawler_schedule = "cron(0 2 * * ? *)"
}
```

**Add IAM Role:**
```hcl
module "dev_data_lake" {
  # ... existing config ...
  
  create_user_role     = true
  user_role_principals = ["arn:aws:iam::123456789012:user/analyst"]
}
```

## Data Migration

### S3 Data Migration

```bash
# Get old and new bucket names
OLD_BUCKET="old-project-data-bucket"
NEW_BUCKET=$(cd environments/dev && terraform output -raw data_bucket_name)

# Sync data
aws s3 sync s3://${OLD_BUCKET}/ s3://${NEW_BUCKET}/ --storage-class INTELLIGENT_TIERING

# Verify
aws s3 ls s3://${NEW_BUCKET}/ --recursive | wc -l
```

### Glue Table Migration

If using Glue Crawler, it will auto-discover tables. Otherwise:

```bash
# Export table definition from old database
aws glue get-table --database-name old_db --name product_sales > table_def.json

# Edit table_def.json to update database name and S3 location

# Create in new database
aws glue create-table --database-name new_db --cli-input-json file://table_def.json
```

## Troubleshooting

### Issue: Bucket name conflicts

**Error**: `BucketAlreadyOwnedByYou`

**Solution**: 
```hcl
# Change project_name to avoid conflicts
project_name = "my-project-v2"
```

### Issue: Terraform state conflicts

**Error**: `Resource already exists in state`

**Solution**:
```bash
# Remove from old state before importing to new
terraform state rm aws_s3_bucket.data_bucket
```

### Issue: Permission denied

**Error**: `AccessDenied` when creating resources

**Solution**:
```bash
# Verify your AWS credentials have necessary permissions
aws sts get-caller-identity
# Ensure you have admin or data-lake-admin role
```

### Issue: Module not found

**Error**: `Module not installed`

**Solution**:
```bash
# Make sure you're in the right directory
cd environments/dev
terraform init
```

## Rollback Plan

If migration fails:

```bash
# 1. Keep legacy infrastructure running - DON'T destroy yet

# 2. Destroy new infrastructure
cd environments/dev
terraform destroy

# 3. Continue using legacy
cd ../../terraform  # or root
# Infrastructure still intact

# 4. Investigate issues and try again when ready
```

## Support and Questions

- **Module Documentation**: See `terraform/modules/*/README.md`
- **Environment Guide**: See `environments/README.md`
- **Examples**: See `environments/examples/`

## Next Steps After Migration

1. **Enable Monitoring** (if not already)
   ```hcl
   enable_monitoring = true
   enable_alarms     = true
   ```

2. **Set Up Lifecycle Policies**
   ```hcl
   enable_lifecycle_policies = true
   results_retention_days    = 30
   ```

3. **Create IAM Roles**
   ```hcl
   create_user_role     = true
   user_role_principals = [...]
   ```

4. **Enable Crawler** (for evolving schemas)
   ```hcl
   enable_crawler = true
   ```

5. **Deploy to Multiple Environments**
   ```bash
   # Deploy to prod with different settings
   cd environments/prod
   terraform init
   terraform apply
   ```

## Migration Timeline

**Small Deployment** (1-5 resources): 1-2 hours  
**Medium Deployment** (5-20 resources): 4-8 hours  
**Large Deployment** (20+ resources): 1-2 days  

Add testing and validation time accordingly.

## Success Criteria

Migration is successful when:

✅ All resources created in new structure  
✅ Athena queries execute successfully  
✅ Data is accessible  
✅ Monitoring shows metrics (if enabled)  
✅ IAM roles work (if created)  
✅ No errors in Terraform plan  
✅ Old infrastructure can be destroyed safely  

---

**Need Help?** Open an issue or refer to the comprehensive module documentation.
