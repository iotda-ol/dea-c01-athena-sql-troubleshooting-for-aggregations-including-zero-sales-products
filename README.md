# DEA-C01: Athena SQL Troubleshooting for Aggregations Including Zero Sales Products

This repository demonstrates how to troubleshoot Amazon Athena SQL queries to ensure correct aggregation results. It focuses on handling date-based filters, grouping logic, and edge cases where products with zero sales must be included in query results, following AWS Certified Data Analytics - Specialty (DEA-C01) exam best practices.

## 🚀 NEW: Maximum Modularization & Terraform Excellence

This repository now features **enterprise-grade modular architecture** with maximum reusability:

### 🎯 What's New

#### 8 Production-Ready Terraform Modules
- ✅ **Core Modules** - S3, Glue, Athena with best practices
- ✅ **Advanced Modules** - S3 Lifecycle, CloudWatch Monitoring, Glue Crawler, IAM Security
- ✅ **Composite Module** - Complete data lake in one module

#### Environment-Specific Configurations
- ✅ **Dev Environment** - Cost-optimized for development
- ✅ **Prod Environment** - Full monitoring, security, compliance
- ✅ **Example Configs** - Quick-start templates

#### Comprehensive Documentation
- ✅ **45+ New Files** - Modules, environments, examples
- ✅ **20+ READMEs** - Detailed usage guides
- ✅ **Architecture Docs** - Complete system design
- ✅ **Migration Guide** - Step-by-step upgrade path

**Quick Start - Choose Your Path:**

**Path 1: Use Composite Module (Easiest)**
```bash
cd environments/dev
terraform init
terraform apply
```

**Path 2: Use Automation Scripts**
```bash
./scripts/deploy.sh        # Deploy infrastructure
./scripts/upload-data.sh   # Upload sample data
./scripts/run-query.sh     # Execute queries
```

**Path 3: Custom Configuration**
```bash
cp -r environments/examples/basic-setup ./my-project
cd my-project
# Edit configuration
terraform init && terraform apply
```

📚 **Essential Documentation:**
- [📐 Architecture Overview](ARCHITECTURE.md) - System design and patterns
- [🔄 Migration Guide](MIGRATION_GUIDE.md) - Upgrade from legacy structure
- [📦 Module Library](terraform/modules/README.md) - All 8 modules documented
- [🌍 Environment Guide](environments/README.md) - Dev/Prod configurations

---

## 📋 Table of Contents

- [Overview](#overview)
- [Learning Objectives](#learning-objectives)
- [The Problem](#the-problem)
- [Repository Structure](#repository-structure)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Understanding the Queries](#understanding-the-queries)
- [Key Concepts](#key-concepts)
- [DEA-C01 Exam Relevance](#dea-c01-exam-relevance)
- [Usage Instructions](#usage-instructions)
- [Expected Results](#expected-results)
- [Additional Resources](#additional-resources)
- [Contributing](#contributing)
- [License](#license)

## 🎯 Overview

This project addresses a common SQL anti-pattern in Amazon Athena: **incorrectly filtering data before aggregation, which excludes products with zero sales**. This is a critical concept for the DEA-C01 certification exam and real-world data analytics.

### What You'll Learn

- The difference between `WHERE` and `HAVING` clauses in SQL aggregations
- How SQL query evaluation order affects results
- Proper techniques for date-based filtering in Athena
- Best practices for ensuring complete aggregation results
- How to avoid common pitfalls in data analytics queries

## 🎓 Learning Objectives

By working through this repository, you will:

1. **Understand SQL Evaluation Order**: Learn how SQL processes queries (FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY)
2. **Master Aggregation Filtering**: Differentiate between row-level filtering (WHERE) and aggregate-level filtering (HAVING)
3. **Handle Edge Cases**: Ensure your queries include all relevant data, including zero-value records
4. **Apply DEA-C01 Best Practices**: Follow AWS-recommended patterns for Athena query optimization
5. **Debug Production Issues**: Identify and fix queries that produce incomplete results

## 🔍 The Problem

### Common Mistake

Many analysts write queries like this:

```sql
SELECT 
    product_id,
    product_name,
    SUM(quantity_sold) as total_quantity
FROM product_sales
WHERE quantity_sold > 0  -- ❌ This excludes products with ONLY zero sales!
GROUP BY product_id, product_name;
```

**Issue**: Products that have *only* zero-sale transactions are completely excluded from results because the `WHERE` clause filters rows *before* aggregation.

### Correct Approach

```sql
SELECT 
    product_id,
    product_name,
    SUM(quantity_sold) as total_quantity
FROM product_sales
GROUP BY product_id, product_name
HAVING SUM(quantity_sold) >= 0;  -- ✅ Includes all products, even those with zero sales
```

Or even simpler (if you want all products):

```sql
SELECT 
    product_id,
    product_name,
    SUM(quantity_sold) as total_quantity
FROM product_sales
GROUP BY product_id, product_name;
```

## 📁 Repository Structure

```
.
├── README.md                           # This file
├── ARCHITECTURE.md                     # 🆕 Complete architecture documentation
├── MIGRATION_GUIDE.md                  # 🆕 Legacy to modular migration guide
├── QUICK_REFERENCE.md                  # Quick reference guide
│
├── data/
│   └── product_sales.csv               # Sample sales data
│
├── docs/                               # Learning documentation
│   ├── dea_c01_best_practices.md       # Athena best practices
│   ├── expected_outputs.md             # Expected query results
│   └── sql_evaluation_order.md         # SQL evaluation order
│
├── sql/                                # SQL library
│   ├── README.md                       # SQL documentation
│   ├── examples/                       # Example queries
│   ├── templates/                      # Reusable templates
│   └── common/                         # Common patterns
│
├── scripts/                            # Automation scripts
│   ├── README.md
│   ├── deploy.sh
│   ├── upload-data.sh
│   ├── run-query.sh
│   └── cleanup.sh
│
├── terraform/                          # 🆕 Enhanced modular structure
│   ├── README.md                       # Terraform overview
│   ├── main.tf                         # Legacy (backward compatibility)
│   ├── main-modular.tf                 # Modular configuration
│   └── modules/                        # 🆕 8 Production-ready modules
│       ├── README.md                   # Module selection guide
│       │
│       ├── s3/                         # Core: S3 bucket with security
│       ├── glue/                       # Core: Data catalog
│       ├── athena/                     # Core: Query engine
│       │
│       ├── s3-lifecycle/               # 🆕 Cost optimization
│       ├── cloudwatch-athena/          # 🆕 Monitoring & alerts
│       ├── glue-crawler/               # 🆕 Schema discovery
│       ├── iam-athena-user/            # 🆕 Access management
│       │
│       └── data-lake-foundation/       # 🆕 Complete data lake
│           ├── main.tf                 # Composite module
│           ├── variables.tf            # 40+ configuration options
│           ├── outputs.tf
│           └── README.md               # Comprehensive guide
│
├── environments/                       # 🆕 Environment-specific configs
│   ├── README.md                       # Environment comparison
│   │
│   ├── dev/                            # Development environment
│   │   ├── main.tf                     # Dev settings (cost-optimized)
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── README.md
│   │
│   ├── prod/                           # Production environment
│   │   ├── main.tf                     # Prod settings (full monitoring)
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── README.md
│   │
│   └── examples/                       # Example configurations
│       ├── README.md
│       └── basic-setup/                # Minimal quick-start
│           ├── main.tf
│           ├── variables.tf
│           ├── outputs.tf
│           ├── terraform.tfvars.example
│           └── README.md
│
├── queries/                            # Legacy queries (backward compatibility)
│   ├── 01_incorrect_query.sql
│   ├── 02_correct_query.sql
│   ├── 03_alternative_correct_query.sql
│   └── 04_all_products_query.sql
│
├── main.tf                             # Legacy root (backward compatibility)
├── variables.tf                        # Legacy root
└── outputs.tf                          # Legacy root
```

### 🎯 Key Directories

| Directory | Purpose | Key Features |
|-----------|---------|--------------|
| **terraform/modules/** | 8 reusable modules | Core + Advanced + Composite |
| **environments/** | Environment configs | Dev, Prod, Examples |
| **sql/** | SQL library | Templates, Examples, Patterns |
| **scripts/** | Automation | Deploy, Upload, Query, Cleanup |
| **docs/** | Learning | Best practices, Guides |

### NEW: Enhanced Structure

This repository now features a **highly modular and organized structure**:

- **`terraform/modules/`**: Reusable infrastructure modules for S3, Glue, and Athena
- **`sql/`**: Organized SQL library with examples, templates, and common patterns
- **`scripts/`**: Automation scripts for deployment, data upload, and cleanup
- **Backward compatibility**: Legacy files remain for existing users

## 📋 Prerequisites

### Required

- AWS Account with appropriate permissions
- AWS CLI configured
- Terraform >= 1.0
- Basic understanding of SQL

### Optional (for local testing)

- Python 3.x with pandas (for CSV exploration)
- SQL client (DBeaver, pgAdmin, etc.)

## 🚀 Quick Start

### Option A: Using Automation Scripts (Recommended)

The easiest way to get started is using the provided automation scripts:

```bash
# 1. Clone the repository
git clone https://github.com/iotda-ol/dea-c01-athena-sql-troubleshooting-for-aggregations-including-zero-sales-products.git
cd dea-c01-athena-sql-troubleshooting-for-aggregations-including-zero-sales-products

# 2. Deploy infrastructure (uses modular Terraform configuration)
./scripts/deploy.sh

# 3. Upload sample data
./scripts/upload-data.sh

# 4. Run example queries
./scripts/run-query.sh

# 5. When done, clean up resources
./scripts/cleanup.sh
```

**Benefits of using scripts**:
- Automatic validation of prerequisites
- Choice between legacy and modular infrastructure
- Guided workflow with prompts
- Automatic error handling
- Query execution with formatted results

See [scripts/README.md](scripts/README.md) for detailed script documentation.

### Option B: Manual Deployment (Advanced)

If you prefer manual control:

#### 1. Clone the Repository

```bash
git clone https://github.com/iotda-ol/dea-c01-athena-sql-troubleshooting-for-aggregations-including-zero-sales-products.git
cd dea-c01-athena-sql-troubleshooting-for-aggregations-including-zero-sales-products
```

#### 2. Deploy Infrastructure

**Using Modular Configuration (Recommended)**:

```bash
cd terraform

# Use modular configuration
cp main-modular.tf main.tf
cp outputs-modular.tf outputs.tf

# Initialize and deploy
terraform init
terraform plan
terraform apply
```

**Using Legacy Configuration**:

```bash
# Legacy files are already in terraform/ directory
cd terraform
terraform init
terraform plan
terraform apply
```

This will create:
- S3 bucket for source data
- S3 bucket for Athena query results
- Glue Data Catalog database
- Glue table for product_sales
- Athena workgroup

#### 3. Upload Sample Data

```bash
# Get the data bucket name from Terraform outputs
cd terraform
DATA_BUCKET=$(terraform output -raw data_bucket_name)

# Upload the CSV file
aws s3 cp ../data/product_sales.csv s3://${DATA_BUCKET}/product_sales/
```

#### 4. Run Queries in Athena

**Option 1: AWS Console**

1. Open the [AWS Athena Console](https://console.aws.amazon.com/athena/)
2. Select the workgroup created by Terraform
3. Run the queries from the `sql/examples/` directory
4. Compare the results

**Option 2: Using AWS CLI**

```bash
# Use the run-query.sh script (recommended)
./scripts/run-query.sh

# Or manually with AWS CLI
cd terraform
DATABASE=$(terraform output -raw glue_database_name)
WORKGROUP=$(terraform output -raw athena_workgroup_name)
RESULTS_BUCKET=$(terraform output -raw athena_results_bucket_name)

aws athena start-query-execution \
    --query-string "$(cat ../sql/examples/02_correct_query.sql)" \
    --query-execution-context Database="$DATABASE" \
    --result-configuration OutputLocation="s3://${RESULTS_BUCKET}/query-results/" \
    --work-group "$WORKGROUP"
```

## 🔬 Understanding the Queries

### Query 1: Incorrect (Excludes Zero-Sale Products)

**File**: `sql/examples/01_incorrect_query.sql` (also in `queries/01_incorrect_query.sql`)

**Problem**: Uses `WHERE quantity_sold > 0`, which filters out rows *before* aggregation.

**Result**: Products 108 (Docking Station) and 109 (Cable) are missing because they only have zero-sale transactions.

### Query 2: Correct (Includes All Products)

**File**: `sql/examples/02_correct_query.sql` (also in `queries/02_correct_query.sql`)

**Solution**: Uses `HAVING` clause to filter *after* aggregation, ensuring all products appear in results.

**Result**: All products (101-109) appear, including those with zero sales.

### Query 3: Alternative Correct Approach

**File**: `sql/examples/03_alternative_correct_query.sql` (also in `queries/03_alternative_correct_query.sql`)

**Solution**: Uses a CTE to separate filtering logic from aggregation.

**Benefit**: Cleaner code structure and easier to understand.

### Query 4: View All Products

**File**: `sql/examples/04_all_products_query.sql` (also in `queries/04_all_products_query.sql`)

**Purpose**: Shows raw data to verify which products have zero-sale transactions.

## 🆕 NEW: Reusable SQL Templates

The `sql/templates/` directory contains customizable query templates:

### 1. Sales Aggregation Template

**File**: `sql/templates/sales_aggregation_template.sql`

Customize for any sales aggregation scenario:
- Product performance summaries
- Revenue analysis
- Time-filtered aggregations
- Conditional metrics

### 2. Time-Based Analysis Template

**File**: `sql/templates/time_based_analysis_template.sql`

Analyze trends by:
- Daily, weekly, monthly, quarterly, or yearly periods
- Year-over-year comparisons
- Seasonal patterns

### 3. Product Ranking Template

**File**: `sql/templates/product_ranking_template.sql`

Identify top/bottom performers:
- Best sellers by revenue or quantity
- Worst performers needing attention
- Products with zero sales

**Usage Example**:

```bash
# Copy a template
cp sql/templates/sales_aggregation_template.sql my_analysis.sql

# Edit to replace placeholders
# {database_name} → your_database
# {table_name} → your_table
# {start_date} → 2024-01-01

# Run with the script
./scripts/run-query.sh
# Select "Custom query file"
# Enter: my_analysis.sql
```

See [sql/README.md](sql/README.md) for complete documentation.

### Query 4: View All Products

**File**: `queries/04_all_products_query.sql`

**Purpose**: Shows raw data to verify which products have zero-sale transactions.

## 🔑 Key Concepts

### SQL Evaluation Order

Understanding how SQL evaluates queries is critical:

```
1. FROM       - Identify source tables
2. WHERE      - Filter rows BEFORE aggregation
3. GROUP BY   - Group rows for aggregation
4. Aggregate  - Perform SUM, COUNT, etc.
5. HAVING     - Filter AFTER aggregation
6. SELECT     - Choose columns to return
7. ORDER BY   - Sort results
8. LIMIT      - Restrict row count
```

### WHERE vs HAVING

| Aspect | WHERE | HAVING |
|--------|-------|--------|
| **Timing** | Before aggregation | After aggregation |
| **Purpose** | Filter individual rows | Filter aggregated results |
| **Can use aggregates** | ❌ No | ✅ Yes |
| **Performance** | ⚡ Better (filters early) | 🐌 Slower (aggregates first) |
| **Use case** | Row-level conditions | Aggregate-level conditions |

### Date Filtering Best Practices

**❌ Avoid** (excludes products with only zero sales):
```sql
WHERE YEAR(CAST(sale_date AS DATE)) = 2024
  AND quantity_sold > 0  -- This is the problem: filters out zero-sale records
```

**✅ Prefer** (includes products with zero sales):
```sql
GROUP BY YEAR(CAST(sale_date AS DATE))
HAVING YEAR(CAST(sale_date AS DATE)) = 2024
-- No quantity_sold filter, so zero-sale products are included
```

**⚡ Best for Performance** (if table is partitioned by year):
```sql
WHERE year = 2024  -- Uses partition pruning, no quantity filter
GROUP BY product_id
-- Includes all products for 2024, including those with zero sales
```

## 📊 DEA-C01 Exam Relevance

This repository directly addresses several DEA-C01 exam domains:

### Domain 1: Collection (18%)
- Understanding data ingestion to S3
- Glue Data Catalog schema definition

### Domain 2: Storage and Data Management (22%)
- S3 bucket configuration
- Data versioning and lifecycle

### Domain 3: Processing (24%)
- **SQL query optimization**
- **Aggregation best practices**
- **Query troubleshooting**

### Domain 4: Analysis and Visualization (18%)
- Athena query performance
- Result interpretation
- Cost optimization

### Domain 5: Security (18%)
- S3 bucket policies
- Encryption at rest and in transit

## 📖 Usage Instructions

### Running the Incorrect Query

```sql
-- In Athena Console, run:
-- queries/01_incorrect_query.sql

-- Expected: 7 products (missing products 108 and 109)
```

### Running the Correct Query

```sql
-- In Athena Console, run:
-- queries/02_correct_query.sql

-- Expected: 9 products (all products including 108 and 109 with zero sales)
```

### Comparing Results

1. Run both queries
2. Note the difference in row counts
3. Identify which products are missing in the incorrect query
4. Understand *why* they're missing (zero-sale filtering)

## 📈 Expected Results

### Incorrect Query Output

```
product_id | product_name    | total_quantity | total_revenue
-----------|-----------------|----------------|---------------
101        | Laptop          | 30             | 26999.70
102        | Mouse           | 75             | 2249.25
103        | Keyboard        | 49             | 3919.51
104        | Monitor         | 18             | 6299.82
105        | Webcam          | 5              | 449.95
106        | Headphones      | 7              | 1049.93
107        | USB Hub         | 3              | 119.97
```

**Missing**: Products 108 and 109

### Correct Query Output

```
product_id | product_name      | total_quantity | total_revenue
-----------|-------------------|----------------|---------------
101        | Laptop            | 30             | 26999.70
102        | Mouse             | 75             | 2249.25
103        | Keyboard          | 49             | 3919.51
104        | Monitor           | 18             | 6299.82
105        | Webcam            | 5              | 449.95
106        | Headphones        | 7              | 1049.93
107        | USB Hub           | 3              | 119.97
108        | Docking Station   | 0              | 0.00
109        | Cable             | 0              | 0.00
```

**Complete**: All products included, even those with zero sales

## 📚 Additional Resources

### Documentation in This Repo

#### Core Documentation
- [`docs/dea_c01_best_practices.md`](docs/dea_c01_best_practices.md) - Comprehensive Athena SQL best practices
- [`docs/sql_evaluation_order.md`](docs/sql_evaluation_order.md) - Detailed explanation of SQL query evaluation
- [`docs/expected_outputs.md`](docs/expected_outputs.md) - Expected results for each query

#### NEW: Module Documentation
- [`terraform/README.md`](terraform/README.md) - Terraform modules documentation and usage
- [`terraform/modules/s3/README.md`](terraform/modules/s3/README.md) - S3 bucket module
- [`terraform/modules/glue/README.md`](terraform/modules/glue/README.md) - Glue catalog module
- [`terraform/modules/athena/README.md`](terraform/modules/athena/README.md) - Athena workgroup module

#### NEW: SQL Library
- [`sql/README.md`](sql/README.md) - Complete SQL library documentation
- [`sql/common/functions.sql`](sql/common/functions.sql) - Common SQL functions reference
- [`sql/common/aggregation_patterns.sql`](sql/common/aggregation_patterns.sql) - Aggregation patterns

#### NEW: Automation Scripts
- [`scripts/README.md`](scripts/README.md) - Scripts documentation and usage

### External Resources

- [AWS Athena Documentation](https://docs.aws.amazon.com/athena/)
- [Presto SQL Functions](https://prestodb.io/docs/current/functions.html)
- [DEA-C01 Exam Guide](https://aws.amazon.com/certification/certified-data-analytics-specialty/)
- [AWS Well-Architected Framework - Analytics Lens](https://docs.aws.amazon.com/wellarchitected/latest/analytics-lens/analytics-lens.html)

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/improvement`)
3. Commit your changes (`git commit -am 'Add new query example'`)
4. Push to the branch (`git push origin feature/improvement`)
5. Open a Pull Request

## 📄 License

This project is provided as-is for educational purposes. Use at your own discretion.

## ⚠️ Cost Considerations

Running queries in Athena incurs costs based on data scanned. The sample data in this repository is minimal, but always:

- Monitor your AWS costs
- Use `LIMIT` clauses when testing
- Clean up resources when done: `terraform destroy`

## 🧹 Cleanup

To avoid ongoing AWS charges:

```bash
# Remove all Terraform-managed resources
## 🧹 Cleanup

To avoid ongoing AWS charges, destroy all resources when done.

### Using the Cleanup Script (Recommended)

```bash
./scripts/cleanup.sh
```

The script will:
- Warn about destructive operation
- Empty S3 buckets automatically
- Destroy all Terraform resources
- Require explicit confirmation

### Manual Cleanup

```bash
# Navigate to Terraform directory
cd terraform

# Empty S3 buckets first (required)
DATA_BUCKET=$(terraform output -raw data_bucket_name)
RESULTS_BUCKET=$(terraform output -raw athena_results_bucket_name)

aws s3 rm "s3://${DATA_BUCKET}" --recursive
aws s3 rm "s3://${RESULTS_BUCKET}" --recursive

# Destroy infrastructure
terraform destroy

# Confirm deletion when prompted
```

**Note**: This will delete the S3 buckets and all data.

---

## 🎯 Key Features of This Repository

### ✅ Modular Architecture
- **Reusable Terraform modules** for S3, Glue, and Athena
- **Separation of concerns** with clear module boundaries
- **Easy to customize** and extend for your own projects

### ✅ Organized SQL Library
- **Example queries** demonstrating correct and incorrect patterns
- **Reusable templates** for common analytics scenarios
- **Pattern library** with best practices
- **Clear documentation** for each component

### ✅ Automation Scripts
- **One-command deployment** with validation
- **Automated data upload** and verification
- **Query execution** with formatted results
- **Safe cleanup** with confirmation prompts

### ✅ Educational Focus
- **Comprehensive documentation** aligned with DEA-C01 exam
- **Clear explanations** of SQL evaluation order
- **Best practices** for Athena query optimization
- **Real-world examples** with practical applications

---

**Happy Learning! 🚀**

For questions or issues, please open an issue on GitHub.
