# Environments Directory

This directory contains environment-specific Terraform configurations for deploying the data lake infrastructure.

## Structure

```
environments/
├── dev/              # Development environment
├── staging/          # Staging environment (template)
├── prod/             # Production environment
└── examples/         # Example configurations
    └── basic-setup/  # Minimal setup example
```

## Quick Start

### Deploy Development Environment

```bash
cd environments/dev
terraform init
terraform apply
```

### Deploy Production Environment

```bash
cd environments/prod

# Create terraform.tfvars with your configuration
# See prod/README.md for details

terraform init
terraform apply
```

## Environment Comparison

| Feature | Dev | Staging | Prod |
|---------|-----|---------|------|
| **Versioning** | ❌ No | ✅ Yes | ✅ Yes |
| **Retention** | 7 days | 14 days | 30 days |
| **Monitoring** | ❌ No | ⚠️ Basic | ✅ Full |
| **Alarms** | ❌ No | ⚠️ Optional | ✅ Yes |
| **MFA** | ❌ No | ⚠️ Optional | ✅ Required |
| **CTAS** | ✅ Allowed | ⚠️ Optional | ❌ Disabled |
| **Cost** | $ Low | $$ Medium | $$$ Higher |

## Best Practices

1. **Separate Environments**: Always use separate AWS accounts or at minimum separate regions
2. **Consistent Naming**: Use `project_name` variable consistently across environments
3. **Tag Everything**: Ensure proper tagging for cost allocation
4. **Test in Dev First**: Always test changes in dev before applying to prod
5. **Backup Production**: Enable versioning and consider cross-region replication
6. **Monitor Costs**: Use AWS Cost Explorer to track spending per environment

## Creating a New Environment

To create a new environment (e.g., staging):

```bash
# Copy from dev or prod template
cp -r environments/dev environments/staging

# Edit main.tf to adjust settings
# Update environment = "staging"
# Adjust monitoring, retention, etc.

cd environments/staging
terraform init
terraform apply
```

## Environment Variables

Each environment supports these variables:

- `project_name` - Name of your project
- `aws_region` - AWS region for deployment
- `enable_monitoring` - Enable CloudWatch monitoring
- `enable_crawler` - Enable Glue Crawler
- `create_user_role` - Create IAM role for users

See individual environment READMEs for details.

## Modules Used

All environments use the [data-lake-foundation](../terraform/modules/data-lake-foundation/) composite module which includes:

- S3 buckets (data + results)
- Glue catalog
- Athena workgroup
- Optional monitoring
- Optional crawler
- Optional IAM roles

## Migration from Legacy

If you're using the legacy root-level Terraform files:

**Old approach:**
```bash
cd /path/to/repo
terraform apply  # Uses root main.tf
```

**New approach:**
```bash
cd /path/to/repo/environments/dev
terraform init
terraform apply
```

Benefits:
- ✅ Cleaner separation
- ✅ Reusable modules
- ✅ Environment-specific settings
- ✅ Easier to manage multiple environments
