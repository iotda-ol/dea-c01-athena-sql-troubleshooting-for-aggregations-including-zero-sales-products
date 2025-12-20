# Terraform Modules

This directory contains the modular Terraform infrastructure for the Athena SQL troubleshooting project.

## Structure

```
terraform/
├── main.tf                # Legacy monolithic configuration
├── main-modular.tf        # NEW: Modular configuration using modules
├── variables.tf           # Input variables
├── outputs.tf             # Legacy outputs
├── outputs-modular.tf     # NEW: Modular outputs
└── modules/               # Reusable Terraform modules
    ├── s3/               # S3 bucket module
    ├── glue/             # Glue catalog module
    └── athena/           # Athena workgroup module
```

## Usage

### Using Modular Configuration (Recommended)

The modular configuration provides better code organization and reusability:

```bash
# Initialize Terraform
terraform init

# Use the modular configuration
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

To use the modular configuration, you can either:

1. **Option A**: Rename files (recommended for new projects)
   ```bash
   mv main.tf main-legacy.tf
   mv main-modular.tf main.tf
   mv outputs.tf outputs-legacy.tf
   mv outputs-modular.tf outputs.tf
   ```

2. **Option B**: Use `-target` flag to apply specific modules
   ```bash
   terraform apply -target=module.data_bucket
   terraform apply -target=module.glue_catalog
   ```

### Using Legacy Configuration

The original monolithic configuration is preserved in `main.tf` for backward compatibility.

## Modules

Each module is self-contained and reusable:

- **[s3/](modules/s3/README.md)**: Creates S3 buckets with security best practices
- **[glue/](modules/glue/README.md)**: Creates Glue catalog databases and tables
- **[athena/](modules/athena/README.md)**: Creates Athena workgroups with proper configuration

## Benefits of Modular Approach

1. **Reusability**: Modules can be used across multiple projects
2. **Maintainability**: Changes to infrastructure patterns can be made in one place
3. **Testing**: Modules can be tested independently
4. **Documentation**: Each module has its own README with usage examples
5. **Separation of Concerns**: Clear boundaries between different infrastructure components

## Migration Guide

To migrate from the legacy to modular configuration:

1. Review the modular configuration files
2. Ensure all required variables are set
3. Run `terraform plan` to verify changes
4. Use `terraform state mv` if needed to preserve existing resources
5. Apply the new configuration

## Variables

See [variables.tf](variables.tf) for all available configuration options.

## Outputs

See [outputs-modular.tf](outputs-modular.tf) for all available outputs from the modular configuration.
