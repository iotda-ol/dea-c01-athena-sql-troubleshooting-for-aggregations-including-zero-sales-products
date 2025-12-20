# SQL Query Evaluation Order in Amazon Athena

Understanding the order in which Athena (and SQL in general) evaluates query clauses is critical for writing correct queries, especially when dealing with aggregations.

## Standard SQL Evaluation Order

SQL queries are evaluated in this order, regardless of how you write them:

```
1. FROM       - Identify source tables
2. WHERE      - Filter individual rows BEFORE aggregation
3. GROUP BY   - Group rows for aggregation
4. Aggregate  - Perform aggregation functions (SUM, COUNT, etc.)
5. HAVING     - Filter aggregated results AFTER aggregation
6. SELECT     - Choose columns to return
7. DISTINCT   - Remove duplicate rows
8. ORDER BY   - Sort the results
9. LIMIT      - Restrict number of rows returned
```

## Key Implications for Our Example

### The Problem with WHERE Clause

```sql
SELECT product_id, SUM(quantity_sold) as total
FROM product_sales
WHERE quantity_sold > 0  -- This filters BEFORE aggregation
GROUP BY product_id;
```

**Evaluation:**
1. FROM: Load product_sales table
2. **WHERE: Remove rows where quantity_sold = 0** ← Problem starts here
3. GROUP BY: Group remaining rows by product_id
4. Aggregate: Sum the quantity_sold (only non-zero values remain)
5. SELECT: Return product_id and total

**Result**: Products with only zero-sale transactions are completely excluded.

### The Solution with HAVING Clause

```sql
SELECT product_id, SUM(quantity_sold) as total
FROM product_sales
GROUP BY product_id
HAVING SUM(quantity_sold) >= 0;  -- This filters AFTER aggregation
```

**Evaluation:**
1. FROM: Load product_sales table
2. GROUP BY: Group all rows by product_id
3. Aggregate: Sum quantity_sold for each product (includes zeros)
4. **HAVING: Filter aggregated results** ← Filters happen after aggregation
5. SELECT: Return product_id and total

**Result**: All products appear, including those with zero total sales.

## Year Extraction Best Practices

### ❌ Incorrect: Year in WHERE Clause

```sql
WHERE YEAR(CAST(sale_date AS DATE)) = 2024
  AND quantity_sold > 0
```

Problems:
- Filters rows before aggregation
- Excludes zero-sale products
- Cannot reference aliases defined in SELECT

### ✅ Correct: Year in GROUP BY and HAVING

```sql
SELECT 
    product_id,
    YEAR(CAST(sale_date AS DATE)) as sale_year,
    SUM(quantity_sold) as total
FROM product_sales
GROUP BY 
    product_id,
    YEAR(CAST(sale_date AS DATE))
HAVING 
    YEAR(CAST(sale_date AS DATE)) = 2024
```

Benefits:
- Includes all products in aggregation
- Filters after grouping
- Maintains data integrity

## DEA-C01 Exam Considerations

For AWS Certified Data Analytics - Specialty (DEA-C01):

### Key Concepts Tested

1. **Understanding WHERE vs HAVING**
   - WHERE: Row-level filtering (pre-aggregation)
   - HAVING: Aggregate-level filtering (post-aggregation)

2. **Function Evaluation**
   - Date functions in WHERE are evaluated per row
   - Aggregate functions only work in SELECT and HAVING

3. **Query Optimization**
   - WHERE can use partition pruning in partitioned tables
   - HAVING requires full aggregation first

4. **Common Pitfalls**
   - Filtering aggregated data with WHERE (impossible)
   - Using column aliases in WHERE (not allowed)
   - Excluding important data by incorrect WHERE usage

### Best Practices for Athena

1. **Use WHERE for:**
   - Partition pruning (e.g., `WHERE year=2024 AND month=12`)
   - Non-aggregate filtering
   - Performance optimization with indexed columns

2. **Use HAVING for:**
   - Filtering aggregated results
   - Conditions on aggregate functions
   - Post-grouping filters

3. **Date Handling:**
   - Use partition columns when possible
   - Cast string dates to DATE type
   - Extract date parts in SELECT/GROUP BY

4. **Performance:**
   - Filter as early as possible (WHERE) when appropriate
   - Use CTEs for complex logic separation
   - Consider materialized views for repeated aggregations

## Practical Example: Complete Evaluation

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
    SUM(quantity_sold) as total_quantity,
    ROUND(SUM(quantity_sold * price), 2) as total_revenue
FROM yearly_sales
GROUP BY product_id, product_name
HAVING SUM(quantity_sold) >= 0
ORDER BY product_id
LIMIT 100;
```

**Evaluation Order:**
1. CTE evaluation:
   - FROM product_sales
   - WHERE filters for year 2024
   - Creates yearly_sales temporary table
2. Main query:
   - FROM yearly_sales
   - GROUP BY product_id, product_name
   - Aggregate: Calculate sums
   - HAVING: Filter aggregates (includes zeros)
   - SELECT: Choose columns
   - ORDER BY: Sort results
   - LIMIT: Return top 100

**Result**: Correct aggregation including zero-sale products for 2024.

## Summary

- **WHERE** = Filter rows before aggregation (row-level)
- **HAVING** = Filter results after aggregation (aggregate-level)
- **GROUP BY** = Define aggregation groups
- Evaluation order matters more than syntax order
- Understanding this order is critical for DEA-C01 exam and real-world analytics
