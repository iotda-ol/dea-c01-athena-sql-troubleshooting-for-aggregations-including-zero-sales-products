# Terraform Modules - Complete Module Library

This directory contains a comprehensive library of reusable Terraform modules for building AWS data lake infrastructure with Athena, S3, and Glue.

## 📦 Module Categories

### Core Infrastructure Modules
Basic building blocks for data lake infrastructure:

- **[s3](./s3/)** - S3 bucket with security best practices
- **[glue](./glue/)** - Glue Data Catalog database and tables
- **[athena](./athena/)** - Athena workgroup configuration

### Advanced Feature Modules
Enhanced functionality for specific use cases:

- **[s3-lifecycle](./s3-lifecycle/)** - Advanced S3 lifecycle management
- **[cloudwatch-athena](./cloudwatch-athena/)** - Athena monitoring and alerting
- **[glue-crawler](./glue-crawler/)** - Automated schema discovery
- **[iam-athena-user](./iam-athena-user/)** - IAM roles and policies

### Composite Modules
Complete solutions combining multiple modules:

- **[data-lake-foundation](./data-lake-foundation/)** - Full data lake stack

## 🎯 Module Selection Guide

### When to Use Each Module

#### Individual Modules
Use when you need:
- Fine-grained control over each component
- Integration with existing infrastructure
- Custom configurations not supported by composite modules

```hcl
module "my_bucket" {
  source = "./modules/s3"
  # ... custom configuration
}
```

#### Composite Modules
Use when you need:
- Quick setup with best practices
- Consistent configuration across environments
- Simplified management

```hcl
module "data_lake" {
  source = "./modules/data-lake-foundation"
  # ... high-level configuration
}
```

## 📊 Module Comparison

| Module | Use Case | Complexity | Dependencies |
|--------|----------|------------|--------------|
| **s3** | Storage | ⭐ Simple | None |
| **glue** | Catalog | ⭐⭐ Medium | None |
| **athena** | Queries | ⭐⭐ Medium | None |
| **s3-lifecycle** | Cost optimization | ⭐⭐ Medium | S3 bucket |
| **cloudwatch-athena** | Monitoring | ⭐⭐⭐ Advanced | Athena workgroup |
| **glue-crawler** | Automation | ⭐⭐⭐ Advanced | Glue database |
| **iam-athena-user** | Security | ⭐⭐⭐ Advanced | Multiple |
| **data-lake-foundation** | Complete setup | ⭐⭐⭐⭐ Complex | All above |

## 🚀 Quick Start Examples

### Minimal Setup

```hcl
module "data_lake" {
  source = "./modules/data-lake-foundation"
  
  project_name = "my-project"
  environment  = "dev"
  account_id   = "123456789012"
}
```

### Production Setup

```hcl
module "prod_data_lake" {
  source = "./modules/data-lake-foundation"
  
  project_name = "analytics"
  environment  = "prod"
  account_id   = "123456789012"
  
  enable_monitoring    = true
  enable_alarms        = true
  enable_query_logging = true
  
  user_role_principals = ["arn:aws:iam::123456789012:user/analyst"]
  user_role_require_mfa = true
}
```

### Custom Setup with Individual Modules

```hcl
module "data_bucket" {
  source              = "./modules/s3"
  bucket_name         = "my-data-bucket"
  enable_versioning   = true
  enable_encryption   = true
}

module "lifecycle" {
  source    = "./modules/s3-lifecycle"
  bucket_id = module.data_bucket.bucket_id
  
  lifecycle_rules = [
    {
      id              = "archive-old-data"
      enabled         = true
      expiration_days = 90
      transitions     = []
    }
  ]
}

module "glue_db" {
  source        = "./modules/glue"
  database_name = "my_database"
  tables        = { /* ... */ }
}

module "athena_wg" {
  source          = "./modules/athena"
  workgroup_name  = "my-workgroup"
  output_location = "s3://${module.data_bucket.bucket_id}/results/"
}
```

## 📖 Module Documentation

Each module includes comprehensive documentation:

- **README.md** - Overview, usage examples, best practices
- **variables.tf** - Input variables with descriptions
- **outputs.tf** - Output values
- **main.tf** - Resource definitions

## 🏗️ Architecture Patterns

### Pattern 1: Development Environment
- Uses: `data-lake-foundation`
- Features: Minimal monitoring, short retention
- Cost: $ Low

### Pattern 2: Production Environment
- Uses: `data-lake-foundation` with all features
- Features: Full monitoring, long retention, strict security
- Cost: $$$ Higher

### Pattern 3: Custom Integration
- Uses: Individual modules
- Features: Integrated with existing infrastructure
- Cost: $$ Variable

## 🔧 Module Development

### Creating a New Module

1. Create module directory: `modules/my-module/`
2. Add required files:
   - `main.tf` - Resource definitions
   - `variables.tf` - Input variables
   - `outputs.tf` - Output values
   - `README.md` - Documentation
3. Follow naming conventions
4. Include comprehensive examples
5. Add validation where appropriate

### Module Standards

- **Terraform Version**: >= 1.0
- **AWS Provider**: ~> 5.0
- **Naming**: Use descriptive resource names
- **Tags**: Support tag input variable
- **Documentation**: Complete README with examples
- **Validation**: Validate inputs where possible
- **Outputs**: Export all useful attributes

## 📝 Module Naming Conventions

- **Core Resources**: Named after AWS service (s3, glue, athena)
- **Feature Additions**: Named with prefix (s3-lifecycle, cloudwatch-athena)
- **Composite**: Descriptive name (data-lake-foundation)
- **Internal Resources**: Use module name as prefix

## 🔍 Module Discovery

### By Feature

**Need storage?** → `s3`  
**Need cost optimization?** → `s3-lifecycle`  
**Need data catalog?** → `glue`  
**Need schema discovery?** → `glue-crawler`  
**Need query engine?** → `athena`  
**Need monitoring?** → `cloudwatch-athena`  
**Need access control?** → `iam-athena-user`  
**Need everything?** → `data-lake-foundation`

### By Use Case

**Building from scratch?** → `data-lake-foundation`  
**Adding to existing infrastructure?** → Individual modules  
**Optimizing costs?** → `s3-lifecycle`  
**Improving security?** → `iam-athena-user`  
**Adding observability?** → `cloudwatch-athena`  
**Automating discovery?** → `glue-crawler`

## 🧪 Testing Modules

```bash
# Navigate to module
cd modules/s3

# Create test configuration
cat > test.tf <<EOF
module "test" {
  source = "./"
  bucket_name = "test-bucket-123456"
}
EOF

# Initialize and plan
terraform init
terraform plan
```

## 📚 Additional Resources

- [AWS Terraform Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Terraform Module Best Practices](https://www.terraform.io/docs/modules/index.html)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)

## 🤝 Contributing

When contributing new modules:

1. Follow existing module structure
2. Include comprehensive README
3. Add usage examples
4. Document all variables and outputs
5. Test thoroughly
6. Update this index README

## 📊 Module Dependency Graph

```
data-lake-foundation
├── s3 (data bucket)
├── s3 (results bucket)
├── s3-lifecycle (results cleanup)
├── glue (catalog)
├── glue-crawler (discovery)
├── athena (workgroup)
├── cloudwatch-athena (monitoring)
└── iam-athena-user (access)
```

## 🎓 Learning Path

1. **Start Simple**: Use `basic-setup` example
2. **Add Features**: Enable monitoring, lifecycle policies
3. **Customize**: Use individual modules for specific needs
4. **Scale Up**: Deploy to multiple environments
5. **Optimize**: Fine-tune based on usage patterns
