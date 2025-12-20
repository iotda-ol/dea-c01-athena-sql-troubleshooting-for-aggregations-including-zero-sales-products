-- Sales Aggregation Query Template
-- This template can be customized for different aggregation scenarios

-- INSTRUCTIONS:
-- 1. Replace {database_name} with your Glue catalog database name
-- 2. Replace {table_name} with your table name
-- 3. Customize the SELECT, WHERE, GROUP BY, and HAVING clauses as needed
-- 4. Adjust time periods and filters based on your requirements

-- ============================================================================
-- TEMPLATE: Product Sales Summary with Time Filter
-- ============================================================================

SELECT 
    product_id,
    product_name,
    -- Time dimension (uncomment and customize as needed)
    -- YEAR(CAST(sale_date AS DATE)) as sale_year,
    -- MONTH(CAST(sale_date AS DATE)) as sale_month,
    -- QUARTER(CAST(sale_date AS DATE)) as sale_quarter,
    
    -- Aggregated metrics
    COUNT(*) as transaction_count,
    SUM(quantity_sold) as total_quantity,
    ROUND(AVG(quantity_sold), 2) as avg_quantity_per_transaction,
    ROUND(SUM(quantity_sold * price), 2) as total_revenue,
    ROUND(AVG(price), 2) as avg_price,
    MIN(CAST(sale_date AS DATE)) as first_sale_date,
    MAX(CAST(sale_date AS DATE)) as last_sale_date,
    
    -- Conditional metrics (uncomment as needed)
    -- SUM(CASE WHEN quantity_sold > 0 THEN 1 ELSE 0 END) as positive_sale_count,
    -- SUM(CASE WHEN quantity_sold = 0 THEN 1 ELSE 0 END) as zero_sale_count,
    -- ROUND(CAST(SUM(CASE WHEN quantity_sold > 0 THEN 1 ELSE 0 END) AS DOUBLE) / COUNT(*) * 100, 2) as positive_sale_percentage
    
FROM 
    {database_name}.{table_name}
    
WHERE 
    -- Row-level filters (applied BEFORE aggregation)
    -- Customize date range as needed:
    CAST(sale_date AS DATE) >= DATE '{start_date}'  -- Example: DATE '2024-01-01'
    AND CAST(sale_date AS DATE) <= DATE '{end_date}'  -- Example: DATE '2024-12-31'
    -- Add additional filters as needed:
    -- AND product_id IN (101, 102, 103)
    -- AND price > 0
    
GROUP BY 
    product_id,
    product_name
    -- Add time dimensions if using them in SELECT:
    -- , YEAR(CAST(sale_date AS DATE))
    -- , MONTH(CAST(sale_date AS DATE))
    
HAVING 
    -- Aggregate-level filters (applied AFTER aggregation)
    -- Customize thresholds as needed:
    SUM(quantity_sold) >= 0  -- Include products with zero sales
    -- AND SUM(quantity_sold) <= 1000  -- Optional: upper limit
    -- AND COUNT(*) >= 1  -- Optional: minimum transaction count
    
ORDER BY 
    -- Customize sort order:
    total_revenue DESC  -- Sort by highest revenue
    -- product_id ASC  -- Or sort by product ID
    -- total_quantity DESC  -- Or sort by quantity
    
-- LIMIT 100;  -- Uncomment to limit results for testing

-- ============================================================================
-- USAGE EXAMPLES
-- ============================================================================

-- Example 1: All products in 2024
-- Replace {start_date} with '2024-01-01' and {end_date} with '2024-12-31'

-- Example 2: Q1 2024 sales
-- Replace {start_date} with '2024-01-01' and {end_date} with '2024-03-31'

-- Example 3: Last 30 days
-- Replace WHERE clause with:
-- WHERE CAST(sale_date AS DATE) >= CURRENT_DATE - INTERVAL '30' DAY

-- Example 4: Specific products only
-- Add to WHERE clause:
-- AND product_id IN (101, 102, 103)

-- Example 5: High-value products only (in HAVING)
-- Add to HAVING clause:
-- AND SUM(quantity_sold * price) >= 1000
