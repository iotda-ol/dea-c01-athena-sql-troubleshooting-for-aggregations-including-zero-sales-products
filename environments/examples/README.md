# Terraform Module Examples

This directory contains example configurations demonstrating various ways to use the Terraform modules.

## Examples

1. **[basic-setup](./basic-setup/)** - Minimal configuration to get started
2. **[with-monitoring](./with-monitoring/)** - Complete setup with CloudWatch monitoring
3. **[with-crawler](./with-crawler/)** - Automated schema discovery with Glue Crawler
4. **[multi-table](./multi-table/)** - Managing multiple Glue tables
5. **[cross-account](./cross-account/)** - Cross-account access configuration

## Quick Start

Choose an example and copy it to your project:

```bash
# Copy an example
cp -r environments/examples/basic-setup/* ./

# Initialize and apply
terraform init
terraform apply
```

## Customization

Each example includes:
- `main.tf` - Main configuration
- `variables.tf` - Input variables
- `outputs.tf` - Output values
- `README.md` - Specific documentation
- `terraform.tfvars.example` - Example variable values

## Need Help?

Refer to module documentation:
- [Data Lake Foundation](../../terraform/modules/data-lake-foundation/README.md)
- [S3 Module](../../terraform/modules/s3/README.md)
- [Glue Module](../../terraform/modules/glue/README.md)
- [Athena Module](../../terraform/modules/athena/README.md)
