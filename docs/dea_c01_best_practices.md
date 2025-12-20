# DEA-C01 Best Practices for Amazon Athena SQL

This document outlines best practices for Amazon Athena SQL queries, aligned with AWS Certified Data Analytics - Specialty (DEA-C01) exam objectives.

## Table of Contents

1. [Query Optimization](#query-optimization)
2. [Aggregation Best Practices](#aggregation-best-practices)
3. [Date and Time Handling](#date-and-time-handling)
4. [Performance Tuning](#performance-tuning)
5. [Cost Optimization](#cost-optimization)
6. [Common Pitfalls](#common-pitfalls)

## Query Optimization

### 1. Partition Pruning

**Best Practice**: Use partition columns in WHERE clause for optimal performance.

```sql
-- ✅ Good: Uses partition columns
SELECT * FROM sales
WHERE year = 2024 AND month = 12;

-- ❌ Bad: Extracts from date column (scans all data)
SELECT * FROM sales
WHERE YEAR(sale_date) = 2024 AND MONTH(sale_date) = 12;
```

**Why**: Partition pruning reduces the amount of data scanned, directly reducing query cost and execution time.

### 2. Column Selection

**Best Practice**: Select only required columns.

```sql
-- ✅ Good: Select specific columns
SELECT product_id, product_name, quantity_sold
FROM product_sales;

-- ❌ Bad: Select all columns
SELECT * FROM product_sales;
```

**Impact**: Reduces data scanned and network transfer, lowering costs.

### 3. File Formats

**Best Practice**: Use columnar formats (Parquet, ORC) for analytical queries.

```sql
-- Table with Parquet format
CREATE EXTERNAL TABLE sales_parquet (
    product_id INT,
    quantity_sold INT,
    price DECIMAL(10,2)
)
STORED AS PARQUET
LOCATION 's3://bucket/sales-parquet/';
```

**Benefits**:
- 10x-100x less data scanned
- Better compression
- Column pruning optimization
- Faster query execution

## Aggregation Best Practices

### 1. WHERE vs HAVING

**Rule**: Use WHERE for row filtering, HAVING for aggregate filtering.

```sql
-- ✅ Correct: HAVING for aggregate conditions
SELECT product_id, SUM(quantity_sold) as total
FROM product_sales
GROUP BY product_id
HAVING SUM(quantity_sold) > 100;

-- ❌ Incorrect: WHERE cannot filter aggregates
SELECT product_id, SUM(quantity_sold) as total
FROM product_sales
WHERE SUM(quantity_sold) > 100  -- ERROR!
GROUP BY product_id;
```

### 2. Including Zero Values

**Best Practice**: Ensure aggregations include zero values when needed.

```sql
-- ✅ Includes products with zero sales
SELECT 
    product_id,
    COALESCE(SUM(quantity_sold), 0) as total_quantity
FROM product_sales
GROUP BY product_id;

-- ❌ May exclude zero-sale products if filtered incorrectly
SELECT product_id, SUM(quantity_sold) as total_quantity
FROM product_sales
WHERE quantity_sold > 0  -- Excludes zeros
GROUP BY product_id;
```

### 3. Handling NULLs in Aggregations

**Best Practice**: Use COALESCE or IFNULL to handle NULL values.

```sql
-- ✅ Good: Handle NULLs explicitly
SELECT 
    product_id,
    COALESCE(SUM(quantity_sold), 0) as total_quantity,
    COALESCE(AVG(price), 0) as avg_price
FROM product_sales
GROUP BY product_id;
```

**Note**: Most aggregate functions ignore NULL values, but empty groups may return NULL.

## Date and Time Handling

### 1. Date Type Casting

**Best Practice**: Always cast string dates to DATE or TIMESTAMP types.

```sql
-- ✅ Good: Explicit casting
SELECT CAST(sale_date AS DATE) as date_col
FROM product_sales;

-- Alternative: DATE function
SELECT DATE(sale_date)
FROM product_sales;

-- ❌ Bad: Relying on implicit conversion
SELECT sale_date
FROM product_sales
WHERE sale_date > '2024-01-01';
```

### 2. Date Part Extraction

**Best Practice**: Use date functions consistently.

```sql
-- ✅ Good: Standard functions
SELECT 
    YEAR(CAST(sale_date AS DATE)) as year,
    MONTH(CAST(sale_date AS DATE)) as month,
    DAY(CAST(sale_date AS DATE)) as day
FROM product_sales;

-- ✅ Alternative: EXTRACT function
SELECT 
    EXTRACT(YEAR FROM CAST(sale_date AS DATE)) as year,
    EXTRACT(MONTH FROM CAST(sale_date AS DATE)) as month
FROM product_sales;
```

### 3. Date Filtering in GROUP BY

**Best Practice**: Include date parts in GROUP BY when extracting them.

```sql
-- ✅ Correct: Date part in both SELECT and GROUP BY
SELECT 
    YEAR(CAST(sale_date AS DATE)) as sale_year,
    SUM(quantity_sold) as total
FROM product_sales
GROUP BY YEAR(CAST(sale_date AS DATE));

-- ❌ Incorrect: Date part in WHERE excludes data
SELECT SUM(quantity_sold) as total
FROM product_sales
WHERE YEAR(CAST(sale_date AS DATE)) = 2024
-- Missing GROUP BY for proper year-based aggregation
```

## Performance Tuning

### 1. Use CTEs for Complex Queries

**Best Practice**: Break complex queries into Common Table Expressions (CTEs).

```sql
-- ✅ Good: Clear, maintainable
WITH yearly_sales AS (
    SELECT 
        product_id,
        YEAR(CAST(sale_date AS DATE)) as year,
        quantity_sold,
        price
    FROM product_sales
    WHERE YEAR(CAST(sale_date AS DATE)) = 2024
),
aggregated_sales AS (
    SELECT 
        product_id,
        SUM(quantity_sold) as total_quantity,
        SUM(quantity_sold * price) as total_revenue
    FROM yearly_sales
    GROUP BY product_id
)
SELECT * FROM aggregated_sales
WHERE total_revenue > 1000;
```

### 2. Optimize JOIN Operations

**Best Practice**: Put larger table on the left side of JOIN.

```sql
-- ✅ Good: Large table first
SELECT *
FROM large_sales_table l
JOIN small_product_table s ON l.product_id = s.product_id;

-- Less optimal: Small table first
SELECT *
FROM small_product_table s
JOIN large_sales_table l ON s.product_id = l.product_id;
```

### 3. Use EXPLAIN for Query Analysis

**Best Practice**: Use EXPLAIN to understand query execution.

```sql
EXPLAIN
SELECT product_id, SUM(quantity_sold)
FROM product_sales
GROUP BY product_id;
```

## Cost Optimization

### 1. Data Scanned Reduction

**Key Strategies**:
- Use partition pruning
- Select specific columns, not `SELECT *`
- Use columnar formats (Parquet/ORC)
- Implement table bucketing
- Use compression

### 2. Workgroup Configuration

**Best Practice**: Configure workgroups with appropriate limits.

```hcl
resource "aws_athena_workgroup" "optimized" {
  name = "optimized-workgroup"
  
  configuration {
    enforce_workgroup_configuration = true
    bytes_scanned_cutoff_per_query  = 10000000000  # 10 GB limit
    
    result_configuration {
      output_location = "s3://results-bucket/"
      
      encryption_configuration {
        encryption_option = "SSE_S3"
      }
    }
  }
}
```

### 3. Query Result Reuse

**Best Practice**: Enable query result reuse in workgroup.

```sql
-- Results cached for 60 minutes by default
-- Repeated identical queries use cached results
```

## Common Pitfalls

### 1. ❌ Using Column Aliases in WHERE

```sql
-- ❌ ERROR: Cannot reference alias in WHERE
SELECT product_id, quantity_sold as qty
FROM product_sales
WHERE qty > 0;  -- ERROR!

-- ✅ Correct: Use original column name
SELECT product_id, quantity_sold as qty
FROM product_sales
WHERE quantity_sold > 0;
```

### 2. ❌ Incorrect Aggregation Filtering

```sql
-- ❌ Excludes zero-sale products
SELECT product_id, SUM(quantity_sold) as total
FROM product_sales
WHERE quantity_sold > 0
GROUP BY product_id;

-- ✅ Includes all products, filters aggregates
SELECT product_id, SUM(quantity_sold) as total
FROM product_sales
GROUP BY product_id
HAVING SUM(quantity_sold) > 0;
```

### 3. ❌ Not Handling NULL Values

```sql
-- ❌ NULLs may cause unexpected results
SELECT AVG(price) FROM product_sales;

-- ✅ Explicit NULL handling
SELECT COALESCE(AVG(price), 0) as avg_price
FROM product_sales;
```

### 4. ❌ Inefficient Date Filtering

```sql
-- ❌ Scans all data
SELECT * FROM product_sales
WHERE YEAR(CAST(sale_date AS DATE)) = 2024;

-- ✅ Uses partition pruning (if partitioned by year)
SELECT * FROM product_sales
WHERE year = 2024;
```

### 5. ❌ Unnecessary Data Type Conversions

```sql
-- ❌ Repeated casting in every row
SELECT CAST(quantity_sold AS BIGINT) + CAST(quantity_sold AS BIGINT)
FROM product_sales;

-- ✅ Cast once
SELECT CAST(quantity_sold AS BIGINT) * 2
FROM product_sales;
```

## DEA-C01 Exam Tips

### Key Areas to Master

1. **SQL Fundamentals**
   - Query evaluation order (FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY)
   - Aggregate functions and their behavior with NULLs
   - JOIN types and their use cases

2. **Athena-Specific Features**
   - Partition pruning and performance benefits
   - Supported file formats and their trade-offs
   - Cost calculation (based on data scanned)

3. **Data Transformation**
   - Using CTEs and subqueries effectively
   - Window functions for analytics
   - UNNEST for array/map processing

4. **Integration with AWS Services**
   - Glue Data Catalog integration
   - S3 data organization best practices
   - IAM permissions for Athena queries

5. **Performance Optimization**
   - Understanding query execution plans
   - Optimizing for data scanned reduction
   - Workgroup configurations

### Practice Scenarios

1. **Aggregation with zero values**: Ensure queries include products/categories with no activity
2. **Date range queries**: Practice efficient date filtering with partitions
3. **Complex JOINs**: Understand LEFT JOIN vs INNER JOIN for complete data
4. **Window functions**: Calculate running totals, rankings, and moving averages
5. **Cost optimization**: Minimize data scanned while maintaining accuracy

## Summary Checklist

Before running production queries, verify:

- [ ] Using specific column names, not `SELECT *`
- [ ] Partition columns in WHERE clause (if applicable)
- [ ] Correct use of WHERE (row filter) vs HAVING (aggregate filter)
- [ ] Proper date type casting and extraction
- [ ] NULL value handling in aggregations
- [ ] Appropriate GROUP BY columns included
- [ ] Query tested with edge cases (empty results, zero values, NULLs)
- [ ] Columnar format (Parquet/ORC) for large datasets
- [ ] Workgroup limits and result caching configured

## Additional Resources

- AWS Athena Documentation: https://docs.aws.amazon.com/athena/
- Presto SQL Functions: https://prestodb.io/docs/current/functions.html
- DEA-C01 Exam Guide: AWS Certified Data Analytics - Specialty
- AWS Well-Architected Framework: Analytics Lens
