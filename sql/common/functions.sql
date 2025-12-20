-- Common SQL Functions Library
-- Reusable functions and patterns for Athena SQL queries

-- ============================================================================
-- DATE/TIME FUNCTIONS
-- ============================================================================

-- Extract year from date string
-- Usage: YEAR(CAST(sale_date AS DATE))
-- Note: For partitioned tables, use partition column directly instead

-- Extract month from date string
-- Usage: MONTH(CAST(sale_date AS DATE))

-- Extract quarter from date string
-- Usage: QUARTER(CAST(sale_date AS DATE))

-- Date range filter (reusable pattern)
-- WHERE CAST(sale_date AS DATE) BETWEEN DATE '2024-01-01' AND DATE '2024-12-31'

-- ============================================================================
-- AGGREGATION PATTERNS
-- ============================================================================

-- Safe division to avoid division by zero
-- COALESCE(column / NULLIF(divisor, 0), 0)

-- Calculate percentage with null handling
-- ROUND(CAST(numerator AS DOUBLE) / NULLIF(denominator, 0) * 100, 2)

-- Running total pattern (window function)
-- SUM(quantity) OVER (PARTITION BY product_id ORDER BY sale_date)

-- ============================================================================
-- AGGREGATION BEST PRACTICES
-- ============================================================================

-- Include zero values in aggregation
-- Use HAVING instead of WHERE for aggregate filtering
-- Example:
-- SELECT product_id, SUM(quantity_sold) as total
-- FROM product_sales
-- GROUP BY product_id
-- HAVING SUM(quantity_sold) >= 0  -- Includes products with zero sales

-- Filter before aggregation (for non-aggregate conditions)
-- Example:
-- WHERE CAST(sale_date AS DATE) >= DATE '2024-01-01'

-- ============================================================================
-- NULL HANDLING
-- ============================================================================

-- Replace NULL with default value
-- COALESCE(column, 0)

-- Count non-null values
-- COUNT(column)  -- Excludes NULLs

-- Count all rows including nulls
-- COUNT(*)

-- ============================================================================
-- STRING FUNCTIONS
-- ============================================================================

-- Concatenate strings with null safety
-- CONCAT(COALESCE(first_name, ''), ' ', COALESCE(last_name, ''))

-- Case-insensitive search
-- LOWER(product_name) LIKE LOWER('%search_term%')

-- ============================================================================
-- PERFORMANCE OPTIMIZATION PATTERNS
-- ============================================================================

-- Use partition pruning (when tables are partitioned)
-- WHERE year = 2024 AND month = 12  -- Much faster than YEAR(date) = 2024

-- Limit data scanned with column selection
-- SELECT specific_columns  -- Instead of SELECT *

-- Use approximate functions for large datasets
-- APPROX_DISTINCT(column)  -- Instead of COUNT(DISTINCT column)
-- APPROX_PERCENTILE(column, 0.5)  -- Approximate median

-- ============================================================================
-- COMMON TABLE EXPRESSIONS (CTE) PATTERNS
-- ============================================================================

-- Basic CTE structure for readable queries
-- WITH sales_summary AS (
--     SELECT 
--         product_id,
--         SUM(quantity_sold) as total_quantity
--     FROM product_sales
--     WHERE CAST(sale_date AS DATE) >= DATE '2024-01-01'
--     GROUP BY product_id
-- )
-- SELECT * FROM sales_summary WHERE total_quantity > 0;

-- Multiple CTEs for complex transformations
-- WITH 
--     filtered_sales AS (
--         SELECT * FROM product_sales
--         WHERE CAST(sale_date AS DATE) >= DATE '2024-01-01'
--     ),
--     aggregated_sales AS (
--         SELECT product_id, SUM(quantity_sold) as total
--         FROM filtered_sales
--         GROUP BY product_id
--     )
-- SELECT * FROM aggregated_sales;
