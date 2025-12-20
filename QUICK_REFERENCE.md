# Quick Reference Guide

Fast reference for common tasks in the reorganized repository.

## 🚀 Quick Start

```bash
# Complete workflow in 4 commands
./scripts/deploy.sh        # Deploy infrastructure
./scripts/upload-data.sh   # Upload sample data
./scripts/run-query.sh     # Execute queries
./scripts/cleanup.sh       # Clean up resources
```

## 📁 Directory Structure

```
Project Root
├── terraform/          # Modular infrastructure
│   └── modules/       # Reusable modules (s3, glue, athena)
├── sql/               # Organized SQL library
│   ├── examples/      # Example queries
│   ├── templates/     # Reusable templates
│   └── common/        # Pattern library
├── scripts/           # Automation scripts
├── data/              # Sample data
├── docs/              # Documentation
└── queries/           # Legacy queries (backward compatibility)
```

## 🔧 Common Commands

### Deployment

```bash
# Automated (recommended)
./scripts/deploy.sh

# Manual - Legacy
terraform init
terraform apply

# Manual - Modular
cd terraform
cp main-modular.tf main.tf
cp outputs-modular.tf outputs.tf
terraform init
terraform apply
```

### Data Upload

```bash
# Automated
./scripts/upload-data.sh

# Manual
cd terraform
DATA_BUCKET=$(terraform output -raw data_bucket_name)
aws s3 cp ../data/product_sales.csv s3://${DATA_BUCKET}/product_sales/
```

### Query Execution

```bash
# Interactive script
./scripts/run-query.sh

# Direct AWS CLI
cd terraform
aws athena start-query-execution \
    --query-string "$(cat ../sql/examples/02_correct_query.sql)" \
    --query-execution-context Database=$(terraform output -raw glue_database_name) \
    --result-configuration OutputLocation=s3://$(terraform output -raw athena_results_bucket_name)/query-results/ \
    --work-group $(terraform output -raw athena_workgroup_name)
```

### Cleanup

```bash
# Automated (safe with confirmation)
./scripts/cleanup.sh

# Manual
cd terraform
terraform destroy
```

## 📝 SQL Query Quick Reference

### Example Queries (Ready to Run)

| File | Purpose | Location |
|------|---------|----------|
| `01_incorrect_query.sql` | Demonstrates WHERE mistake | `sql/examples/` |
| `02_correct_query.sql` | Correct HAVING approach | `sql/examples/` |
| `03_alternative_correct_query.sql` | CTE solution | `sql/examples/` |
| `04_all_products_query.sql` | View raw data | `sql/examples/` |

### Templates (Customize and Use)

| Template | Use Case | Placeholders |
|----------|----------|--------------|
| `sales_aggregation_template.sql` | Product sales summary | `{database_name}`, `{table_name}`, `{start_date}`, `{end_date}` |
| `time_based_analysis_template.sql` | Trend analysis | `{database_name}`, `{table_name}`, `{start_date}`, `{end_date}` |
| `product_ranking_template.sql` | Top/bottom products | `{database_name}`, `{table_name}`, `{start_date}`, `{end_date}`, `{top_n}` |

### Common Patterns (Copy and Adapt)

| Pattern | File | Description |
|---------|------|-------------|
| Date functions | `sql/common/functions.sql` | YEAR(), MONTH(), date ranges |
| Aggregations | `sql/common/aggregation_patterns.sql` | SUM, AVG, COUNT patterns |
| Window functions | `sql/common/aggregation_patterns.sql` | RANK, ROW_NUMBER, running totals |
| NULL handling | `sql/common/functions.sql` | COALESCE, NULLIF |

## 🏗️ Terraform Module Usage

### Using S3 Module

```hcl
module "my_bucket" {
  source = "./modules/s3"
  
  bucket_name         = "my-bucket-name"
  enable_versioning   = true
  enable_encryption   = true
  block_public_access = true
  
  tags = {
    Environment = "dev"
  }
}
```

### Using Glue Module

```hcl
module "my_catalog" {
  source = "./modules/glue"
  
  database_name = "my_database"
  
  tables = {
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
}
```

### Using Athena Module

```hcl
module "my_workgroup" {
  source = "./modules/athena"
  
  workgroup_name  = "my-workgroup"
  output_location = "s3://my-results-bucket/results/"
  
  encryption_option = "SSE_S3"
  
  tags = {
    Environment = "dev"
  }
}
```

## 🔍 Troubleshooting Quick Fixes

### Scripts not executable

```bash
chmod +x scripts/*.sh
```

### Terraform not in right directory

```bash
# If using modular config
cd terraform
terraform init
```

### Can't find queries

```bash
# Queries are in both locations
ls queries/              # Legacy location
ls sql/examples/         # New organized location
```

### AWS credentials not configured

```bash
aws configure
# Enter Access Key, Secret Key, Region
```

### S3 bucket not empty during cleanup

```bash
# Cleanup script handles this, but if manual:
DATA_BUCKET=$(cd terraform && terraform output -raw data_bucket_name)
aws s3 rm "s3://${DATA_BUCKET}" --recursive
```

## 📊 Key Concepts

### WHERE vs HAVING

```sql
-- WHERE: Before aggregation (row-level filter)
WHERE quantity > 0  -- Excludes zero-quantity rows

-- HAVING: After aggregation (aggregate-level filter)
HAVING SUM(quantity) > 0  -- Includes products with total > 0
```

### Include Zero Values

```sql
-- Include all products, even with zero sales
SELECT product_id, SUM(quantity) as total
FROM sales
GROUP BY product_id
HAVING SUM(quantity) >= 0  -- Note: >= not >
```

### Partition Pruning

```sql
-- Fast (uses partition)
WHERE year = 2024 AND month = 12

-- Slow (scans all data)
WHERE YEAR(date) = 2024 AND MONTH(date) = 12
```

## 📚 Documentation Links

| Topic | File | Description |
|-------|------|-------------|
| Main README | [README.md](README.md) | Project overview |
| Terraform | [terraform/README.md](terraform/README.md) | Module documentation |
| SQL Library | [sql/README.md](sql/README.md) | Query templates and patterns |
| Scripts | [scripts/README.md](scripts/README.md) | Automation script guide |
| Migration | [MIGRATION.md](MIGRATION.md) | Migration guide for existing users |
| Best Practices | [docs/dea_c01_best_practices.md](docs/dea_c01_best_practices.md) | Athena best practices |

## 🎯 Common Workflows

### First Time Setup

```bash
git clone [repo-url]
cd [repo-name]
./scripts/deploy.sh        # Choose modular config
./scripts/upload-data.sh
./scripts/run-query.sh     # Try example queries
```

### Create Custom Query from Template

```bash
# Copy template
cp sql/templates/sales_aggregation_template.sql my_query.sql

# Edit placeholders
vim my_query.sql
# Replace {database_name}, {table_name}, etc.

# Execute
./scripts/run-query.sh
# Select "Custom query file"
# Enter: my_query.sql
```

### Reuse Module in Another Project

```bash
# In your Terraform config
module "analytics_bucket" {
  source = "github.com/iotda-ol/[repo]//terraform/modules/s3"
  
  bucket_name = "my-analytics-bucket"
  # ... other config
}
```

### Test Changes Before Deploying

```bash
cd terraform
terraform plan  # Review changes
terraform apply # If plan looks good
```

## 💡 Tips

1. **Always use scripts for deployment** - they handle validation and errors
2. **Review Terraform plans** before applying
3. **Use SQL templates** as starting points for custom queries
4. **Reference common patterns** from `sql/common/` directory
5. **Check documentation** in each directory's README
6. **Test in dev** before production deployment
7. **Monitor AWS costs** in Cost Explorer
8. **Clean up resources** when not in use

## 🆘 Getting Help

1. Check relevant README:
   - General: [README.md](README.md)
   - Terraform: [terraform/README.md](terraform/README.md)
   - SQL: [sql/README.md](sql/README.md)
   - Scripts: [scripts/README.md](scripts/README.md)

2. Review examples:
   - SQL queries: `sql/examples/`
   - Terraform config: `terraform/main-modular.tf`

3. Check migration guide: [MIGRATION.md](MIGRATION.md)

4. Open GitHub issue with details

## 🔗 External Resources

- [AWS Athena Docs](https://docs.aws.amazon.com/athena/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Presto SQL Reference](https://prestodb.io/docs/current/sql.html)
- [DEA-C01 Exam Guide](https://aws.amazon.com/certification/certified-data-analytics-specialty/)
