# DEA-C01: Athena SQL Troubleshooting for Aggregations Including Zero Sales Products

This repository demonstrates how to troubleshoot Amazon Athena SQL queries to ensure correct aggregation results. It focuses on handling date-based filters, grouping logic, and edge cases where products with zero sales must be included in query results, following AWS Certified Data Analytics - Specialty (DEA-C01) exam best practices.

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
├── main.tf                             # Terraform configuration for AWS infrastructure
├── variables.tf                        # Terraform variables
├── outputs.tf                          # Terraform outputs
├── data/
│   └── product_sales.csv               # Sample sales data with zero-sale products
├── queries/
│   ├── 01_incorrect_query.sql          # Demonstrates the common mistake
│   ├── 02_correct_query.sql            # Fixed version using HAVING clause
│   ├── 03_alternative_correct_query.sql # Alternative solution using CTE
│   └── 04_all_products_query.sql       # Query to view all products
└── docs/
    ├── dea_c01_best_practices.md       # Comprehensive Athena best practices
    ├── expected_outputs.md             # Expected query results
    └── sql_evaluation_order.md         # Detailed SQL evaluation order explanation
```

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

### 1. Clone the Repository

```bash
git clone https://github.com/iotda-ol/dea-c01-athena-sql-troubleshooting-for-aggregations-including-zero-sales-products.git
cd dea-c01-athena-sql-troubleshooting-for-aggregations-including-zero-sales-products
```

### 2. Deploy Infrastructure

```bash
# Initialize Terraform
terraform init

# Review the execution plan
terraform plan

# Deploy resources
terraform apply
```

This will create:
- S3 bucket for source data
- S3 bucket for Athena query results
- Glue Data Catalog database
- Glue table for product_sales
- Athena workgroup

### 3. Upload Sample Data

```bash
# Get the data bucket name from Terraform outputs
DATA_BUCKET=$(terraform output -raw data_bucket_name)

# Upload the CSV file
aws s3 cp data/product_sales.csv s3://${DATA_BUCKET}/product_sales/
```

### 4. Run Queries in Athena

1. Open the [AWS Athena Console](https://console.aws.amazon.com/athena/)
2. Select the workgroup created by Terraform
3. Run the queries from the `queries/` directory
4. Compare the results

## 🔬 Understanding the Queries

### Query 1: Incorrect (Excludes Zero-Sale Products)

**File**: `queries/01_incorrect_query.sql`

**Problem**: Uses `WHERE quantity_sold > 0`, which filters out rows *before* aggregation.

**Result**: Products 108 (Docking Station) and 109 (Cable) are missing because they only have zero-sale transactions.

### Query 2: Correct (Includes All Products)

**File**: `queries/02_correct_query.sql`

**Solution**: Uses `HAVING` clause to filter *after* aggregation, ensuring all products appear in results.

**Result**: All products (101-109) appear, including those with zero sales.

### Query 3: Alternative Correct Approach

**File**: `queries/03_alternative_correct_query.sql`

**Solution**: Uses a CTE to separate filtering logic from aggregation.

**Benefit**: Cleaner code structure and easier to understand.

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

- [`docs/dea_c01_best_practices.md`](docs/dea_c01_best_practices.md) - Comprehensive Athena SQL best practices
- [`docs/sql_evaluation_order.md`](docs/sql_evaluation_order.md) - Detailed explanation of SQL query evaluation
- [`docs/expected_outputs.md`](docs/expected_outputs.md) - Expected results for each query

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
terraform destroy

# Confirm deletion when prompted
```

**Note**: This will delete the S3 buckets and all data.

---

**Happy Learning! 🚀**

For questions or issues, please open an issue on GitHub.
