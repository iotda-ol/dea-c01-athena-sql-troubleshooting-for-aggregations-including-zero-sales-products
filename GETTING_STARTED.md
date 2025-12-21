# Getting Started with Modular Terraform Architecture

Welcome! This guide will help you get started with the enhanced modular Terraform structure.

## 🎯 Choose Your Starting Point

### Option 1: Complete Beginner (Recommended)
**Goal**: Deploy a working data lake in 5 minutes

**Steps**:
```bash
# 1. Navigate to basic example
cd environments/examples/basic-setup

# 2. Create your configuration
cat > terraform.tfvars <<EOF
project_name = "my-first-data-lake"
aws_region   = "us-east-1"
EOF

# 3. Deploy
terraform init
terraform apply

# 4. Get outputs
terraform output

# 5. Upload sample data
aws s3 cp ../../../data/product_sales.csv \
  s3://$(terraform output -raw data_bucket_name)/product_sales/

# 6. Query in Athena console using workgroup from output
```

**What you get**: Basic S3 + Glue + Athena setup

---

### Option 2: Development Environment
**Goal**: Set up a cost-optimized development environment

**Steps**:
```bash
# 1. Navigate to dev environment
cd environments/dev

# 2. Review default configuration
cat main.tf

# 3. Customize (optional)
# Edit variables in terraform.tfvars

# 4. Deploy
terraform init
terraform apply

# 5. Start querying
# See outputs for bucket and workgroup names
```

**What you get**: 
- S3 buckets (data + results)
- Glue database
- Athena workgroup
- 7-day retention
- No monitoring (cost savings)

---

### Option 3: Production Environment
**Goal**: Deploy production-ready infrastructure with monitoring

**Steps**:
```bash
# 1. Navigate to prod environment
cd environments/prod

# 2. Create configuration file
cat > terraform.tfvars <<EOF
project_name = "analytics"
aws_region   = "us-east-1"

# Enable full monitoring
enable_monitoring    = true
enable_alarms        = true
enable_query_logging = true

# Optional: Enable crawler
enable_crawler   = true
crawler_path     = "raw-data/"
crawler_schedule = "cron(0 2 * * ? *)"

# Optional: Create IAM role for analysts
create_user_role = true
user_role_principals = [
  "arn:aws:iam::YOUR-ACCOUNT-ID:user/analyst1"
]

# Glue table definitions
glue_tables = {
  product_sales = {
    location      = "s3://analytics-data-prod-YOUR-ACCOUNT-ID/product_sales/"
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
EOF

# 3. Deploy
terraform init
terraform apply

# 4. Subscribe to SNS alerts (optional)
SNS_ARN=$(terraform output -raw sns_topic_arn)
aws sns subscribe --topic-arn "$SNS_ARN" \
  --protocol email --notification-endpoint your-email@example.com
```

**What you get**:
- Full data lake stack
- Versioning enabled
- 30-day retention
- CloudWatch monitoring
- Cost/performance alarms
- Optional crawler
- Optional IAM roles
- SNS alerting

---

### Option 4: Custom Setup with Individual Modules
**Goal**: Maximum control, integrate with existing infrastructure

**Steps**:
```bash
# 1. Create your own directory
mkdir my-custom-setup
cd my-custom-setup

# 2. Create main.tf
cat > main.tf <<'EOF'
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Use individual modules for precise control
module "data_bucket" {
  source = "../terraform/modules/s3"
  
  bucket_name         = "my-custom-data-bucket"
  enable_versioning   = true
  enable_encryption   = true
  block_public_access = true
}

module "lifecycle" {
  source    = "../terraform/modules/s3-lifecycle"
  bucket_id = module.data_bucket.bucket_id
  
  lifecycle_rules = [
    {
      id      = "archive-old"
      enabled = true
      transitions = [
        { days = 30, storage_class = "GLACIER" }
      ]
      expiration_days = 365
    }
  ]
}

module "glue_catalog" {
  source = "../terraform/modules/glue"
  
  database_name = "my_database"
  tables        = { /* your tables */ }
}

module "athena_workgroup" {
  source = "../terraform/modules/athena"
  
  workgroup_name  = "my-workgroup"
  output_location = "s3://${module.data_bucket.bucket_id}/results/"
}

module "monitoring" {
  source = "../terraform/modules/cloudwatch-athena"
  
  workgroup_name = module.athena_workgroup.workgroup_name
  dashboard_name = "my-dashboard"
  enable_alarms  = true
}
EOF

# 3. Deploy
terraform init
terraform apply
```

**What you get**: Custom combination of modules

---

## 📚 Understanding the Module Library

### Module Tiers

#### Tier 1: Core (Start Here)
Essential building blocks:
- **s3** - Storage buckets
- **glue** - Data catalog
- **athena** - Query engine

#### Tier 2: Advanced (Add Features)
Enhanced capabilities:
- **s3-lifecycle** - Cost optimization
- **cloudwatch-athena** - Monitoring
- **glue-crawler** - Automation
- **iam-athena-user** - Security

#### Tier 3: Composite (Quick Start)
Complete solutions:
- **data-lake-foundation** - Everything in one

### When to Use Each Module

**Use data-lake-foundation when**:
- ✅ Starting from scratch
- ✅ Want best practices by default
- ✅ Need consistent multi-environment setup
- ✅ Prefer simplicity over customization

**Use individual modules when**:
- ✅ Integrating with existing infrastructure
- ✅ Need precise control
- ✅ Have custom requirements
- ✅ Building complex architectures

---

## 🔧 Common Tasks

### Task 1: Upload Data

```bash
# Get bucket name from Terraform output
BUCKET=$(terraform output -raw data_bucket_name)

# Upload CSV file
aws s3 cp my-data.csv s3://${BUCKET}/my-data/

# Verify
aws s3 ls s3://${BUCKET}/my-data/
```

### Task 2: Run a Query

```bash
# Get workgroup and database names
WORKGROUP=$(terraform output -raw workgroup_name)
DATABASE=$(terraform output -raw database_name)

# Run query via AWS CLI
aws athena start-query-execution \
  --query-string "SELECT * FROM product_sales LIMIT 10" \
  --query-execution-context Database="${DATABASE}" \
  --work-group "${WORKGROUP}"
```

Or use the Athena console with the workgroup name from output.

### Task 3: Enable Monitoring (After Initial Deployment)

Edit your `main.tf` or `terraform.tfvars`:

```hcl
# Add these settings
enable_monitoring = true
enable_alarms     = true
```

Then apply:
```bash
terraform apply
```

### Task 4: Add a New Table

Edit your configuration:

```hcl
glue_tables = {
  existing_table = { /* ... */ },
  
  # Add new table
  new_table = {
    location      = "s3://bucket/new-data/"
    input_format  = "org.apache.hadoop.mapred.TextInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat"
    serde_library = "org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe"
    serde_parameters = { "field.delim" = "," }
    parameters = { "classification" = "csv" }
    columns = [
      { name = "id", type = "int" },
      { name = "name", type = "string" }
    ]
  }
}
```

Apply:
```bash
terraform apply
```

### Task 5: Clean Up Resources

```bash
# Destroy everything
terraform destroy

# Confirm when prompted
```

---

## 🎓 Learning Path

### Week 1: Fundamentals
- [ ] Deploy basic-setup example
- [ ] Upload sample data
- [ ] Run queries in Athena console
- [ ] Review module documentation

### Week 2: Development Setup
- [ ] Deploy dev environment
- [ ] Customize configuration
- [ ] Add Glue tables
- [ ] Test with real data

### Week 3: Advanced Features
- [ ] Enable lifecycle policies
- [ ] Set up monitoring
- [ ] Configure crawler
- [ ] Create IAM roles

### Week 4: Production Ready
- [ ] Deploy prod environment
- [ ] Set up alerts
- [ ] Test disaster recovery
- [ ] Document runbooks

---

## 📖 Essential Reading

Before you start, familiarize yourself with:

1. **[Module Library](terraform/modules/README.md)** - All 8 modules explained
2. **[Architecture](ARCHITECTURE.md)** - System design and patterns
3. **[Environments Guide](environments/README.md)** - Dev vs Prod setup
4. **[Migration Guide](MIGRATION_GUIDE.md)** - Upgrade from legacy

---

## ❓ FAQ

**Q: Which environment should I start with?**  
A: Start with `environments/examples/basic-setup` for learning, then move to `environments/dev` for development work.

**Q: Can I use individual modules instead of the composite module?**  
A: Yes! Individual modules give you more control. See Option 4 above.

**Q: How do I migrate from the legacy structure?**  
A: See [MIGRATION_GUIDE.md](MIGRATION_GUIDE.md) for detailed steps.

**Q: What's the difference between dev and prod environments?**  
A: See the comparison table in [environments/README.md](environments/README.md).

**Q: How much will this cost?**  
A: Dev environment: ~$10-30/month. Prod: $50-500+/month depending on usage. See module docs for details.

**Q: Can I use this in production?**  
A: Yes! All modules follow AWS best practices and include security, monitoring, and compliance features.

**Q: How do I get help?**  
A: Check module READMEs, architecture docs, or open a GitHub issue.

---

## 🚀 Next Steps

After completing your first deployment:

1. **Explore Modules**: Read individual module documentation
2. **Enable Features**: Try adding monitoring, lifecycle policies, crawler
3. **Deploy to Prod**: Use prod environment with full features
4. **Customize**: Create your own configurations
5. **Share**: Contribute improvements back to the repository

---

**Ready to start?** Choose an option above and begin deploying!

For questions or issues, refer to the comprehensive documentation or open a GitHub issue.
