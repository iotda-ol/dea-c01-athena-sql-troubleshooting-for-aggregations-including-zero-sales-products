# SQL Query Library

This directory contains organized SQL queries, templates, and reusable patterns for Amazon Athena.

## Directory Structure

```
sql/
├── README.md                           # This file
├── examples/                           # Example queries demonstrating specific concepts
│   ├── 01_incorrect_query.sql         # Common mistake: WHERE filtering before aggregation
│   ├── 02_correct_query.sql           # Correct approach: HAVING for post-aggregation filtering
│   ├── 03_alternative_correct_query.sql # Alternative: Using CTE for clarity
│   └── 04_all_products_query.sql      # View all raw data
├── templates/                          # Reusable query templates
│   ├── sales_aggregation_template.sql  # General sales aggregation template
│   ├── time_based_analysis_template.sql # Time-series analysis template
│   └── product_ranking_template.sql    # Top/bottom performer ranking template
└── common/                             # Reusable SQL patterns and functions
    ├── functions.sql                   # Common SQL functions and patterns
    └── aggregation_patterns.sql        # Aggregation best practices and patterns
```

## Quick Start

### Using Example Queries

The `examples/` directory contains ready-to-run queries that demonstrate specific concepts:

```bash
# View the incorrect approach (for learning)
cat sql/examples/01_incorrect_query.sql

# View the correct approach
cat sql/examples/02_correct_query.sql
```

Run these in the Athena console to see the difference in results.

### Using Templates

Templates are parameterized queries that you can customize for your use case:

1. **Copy a template** to your working directory
2. **Replace placeholders** like `{database_name}`, `{table_name}`, `{start_date}`, etc.
3. **Customize** filters, groupings, and metrics as needed
4. **Run** in Athena console or via AWS CLI

Example workflow:

```bash
# Copy template
cp sql/templates/sales_aggregation_template.sql my_query.sql

# Edit to replace placeholders
# {database_name} → athena_sql_troubleshooting_sales_db
# {table_name} → product_sales
# {start_date} → 2024-01-01
# {end_date} → 2024-12-31

# Run in Athena
aws athena start-query-execution \
    --query-string "$(cat my_query.sql)" \
    --result-configuration OutputLocation=s3://your-results-bucket/ \
    --query-execution-context Database=your_database
```

### Using Common Patterns

The `common/` directory contains reusable SQL patterns and best practices:

- **functions.sql**: Reference for common SQL functions, date handling, null handling, etc.
- **aggregation_patterns.sql**: Templates for different aggregation scenarios

These files serve as a **reference library** - copy patterns from them into your queries as needed.

## Key Concepts

### WHERE vs HAVING

**Critical for correct aggregations:**

- **WHERE**: Filters rows **before** aggregation
  - Use for filtering individual records
  - Cannot use aggregate functions
  - More efficient (less data to aggregate)

- **HAVING**: Filters results **after** aggregation
  - Use for filtering aggregated results
  - Can use aggregate functions
  - Essential for including zero-value products

**Example:**

```sql
-- ❌ WRONG: Excludes products with only zero sales
SELECT product_id, SUM(quantity_sold) as total
FROM product_sales
WHERE quantity_sold > 0  -- Filters BEFORE aggregation
GROUP BY product_id;

-- ✅ CORRECT: Includes all products, even with zero sales
SELECT product_id, SUM(quantity_sold) as total
FROM product_sales
GROUP BY product_id
HAVING SUM(quantity_sold) >= 0;  -- Filters AFTER aggregation
```

### Reusable Patterns

All templates follow these principles:

1. **Modular Design**: Easy to copy and customize
2. **Well-Documented**: Clear comments explaining each section
3. **Parameterized**: Use placeholders for easy customization
4. **Best Practices**: Follow AWS Athena and SQL best practices
5. **Performance-Optimized**: Include tips for query optimization

### Template Placeholders

Common placeholders used in templates:

| Placeholder | Description | Example |
|-------------|-------------|---------|
| `{database_name}` | Glue catalog database name | `sales_db` |
| `{table_name}` | Table name | `product_sales` |
| `{start_date}` | Start date for filtering | `2024-01-01` |
| `{end_date}` | End date for filtering | `2024-12-31` |
| `{grouping_column}` | Column to group by | `product_id` |
| `{measure_column}` | Column to aggregate | `quantity_sold` |
| `{top_n}` | Number of top results | `10` |
| `{threshold}` | Numeric threshold | `100` |

## Available Templates

### 1. Sales Aggregation Template

**File**: `templates/sales_aggregation_template.sql`

**Purpose**: General-purpose sales aggregation with customizable filters and metrics

**Use Cases**:
- Product performance summary
- Revenue analysis
- Transaction count analysis
- Time-filtered aggregations

**Key Features**:
- Multiple aggregation metrics
- Flexible date filtering
- Conditional metrics
- Zero-sale product handling

### 2. Time-Based Analysis Template

**File**: `templates/time_based_analysis_template.sql`

**Purpose**: Analyze trends over time periods (daily, weekly, monthly, quarterly, yearly)

**Use Cases**:
- Monthly sales trends
- Year-over-year comparisons
- Seasonal analysis
- Growth tracking

**Key Features**:
- Multiple time granularities
- Trend analysis
- Growth metrics with LAG function
- Period comparisons

### 3. Product Ranking Template

**File**: `templates/product_ranking_template.sql`

**Purpose**: Identify top and bottom performing products

**Use Cases**:
- Best/worst sellers identification
- Inventory planning
- Product portfolio analysis
- Performance benchmarking

**Key Features**:
- Multiple ranking metrics (revenue, quantity, transactions)
- Top N and bottom N performers
- Includes zero-sale products
- Categorized results

## Best Practices

### 1. Always Include Zero Values When Needed

```sql
-- Include products with zero sales
HAVING SUM(quantity_sold) >= 0

-- Not just
HAVING SUM(quantity_sold) > 0
```

### 2. Use Partition Pruning for Performance

```sql
-- ✅ Good (if table is partitioned by year)
WHERE year = 2024

-- ❌ Bad (scans all data)
WHERE YEAR(CAST(sale_date AS DATE)) = 2024
```

### 3. Select Only Required Columns

```sql
-- ✅ Good
SELECT product_id, product_name, SUM(quantity_sold)

-- ❌ Bad (scans more data)
SELECT *
```

### 4. Use CTEs for Complex Queries

```sql
WITH filtered_sales AS (
    SELECT * FROM sales WHERE date >= '2024-01-01'
),
aggregated AS (
    SELECT product_id, SUM(quantity) as total
    FROM filtered_sales
    GROUP BY product_id
)
SELECT * FROM aggregated WHERE total > 100;
```

### 5. Handle NULLs Appropriately

```sql
-- Use COALESCE for default values
COALESCE(SUM(quantity_sold), 0) as total_quantity

-- Use NULLIF to avoid division by zero
column / NULLIF(divisor, 0)
```

## Examples from This Project

### Example 1: All Products in 2024 (Including Zero Sales)

See `examples/02_correct_query.sql`:

```sql
SELECT 
    product_id,
    product_name,
    YEAR(CAST(sale_date AS DATE)) as sale_year,
    SUM(quantity_sold) as total_quantity,
    ROUND(SUM(quantity_sold * price), 2) as total_revenue
FROM product_sales
GROUP BY 
    product_id, 
    product_name,
    YEAR(CAST(sale_date AS DATE))
HAVING 
    YEAR(CAST(sale_date AS DATE)) = 2024
ORDER BY product_id;
```

### Example 2: Using CTE for Clarity

See `examples/03_alternative_correct_query.sql`:

```sql
WITH yearly_sales AS (
    SELECT 
        product_id,
        product_name,
        YEAR(CAST(sale_date AS DATE)) as sale_year,
        quantity_sold,
        price
    FROM product_sales
    WHERE YEAR(CAST(sale_date AS DATE)) = 2024
)
SELECT 
    product_id,
    product_name,
    sale_year,
    SUM(quantity_sold) as total_quantity,
    ROUND(SUM(quantity_sold * price), 2) as total_revenue
FROM yearly_sales
GROUP BY product_id, product_name, sale_year
ORDER BY product_id;
```

## Contributing

When adding new queries or templates:

1. **Examples**: Add to `examples/` with descriptive names
2. **Templates**: Add to `templates/` with clear documentation
3. **Patterns**: Add to `common/` if it's a reusable pattern
4. **Document**: Include comments explaining the purpose and usage
5. **Test**: Verify queries work with the sample data

## Related Documentation

- [DEA-C01 Best Practices](../docs/dea_c01_best_practices.md)
- [SQL Evaluation Order](../docs/sql_evaluation_order.md)
- [Expected Outputs](../docs/expected_outputs.md)

## Tips for Athena Query Optimization

1. **Use LIMIT when testing**: Add `LIMIT 10` to test queries quickly
2. **Monitor query costs**: Check data scanned in query history
3. **Use EXPLAIN**: Run `EXPLAIN` before complex queries
4. **Approximate functions**: Use `APPROX_DISTINCT()` for large datasets
5. **Columnar formats**: Convert to Parquet for better performance

## Additional Resources

- [AWS Athena SQL Reference](https://docs.aws.amazon.com/athena/latest/ug/ddl-sql-reference.html)
- [Presto Functions](https://prestodb.io/docs/current/functions.html)
- [Athena Best Practices](https://docs.aws.amazon.com/athena/latest/ug/performance-tuning.html)
