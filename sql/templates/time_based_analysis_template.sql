-- Time-Based Analysis Query Template
-- For analyzing sales trends over time periods

-- INSTRUCTIONS:
-- 1. Replace {database_name} and {table_name} with your values
-- 2. Choose your time granularity (daily, weekly, monthly, quarterly, yearly)
-- 3. Customize metrics and filters as needed

-- ============================================================================
-- TEMPLATE: Time-Based Sales Analysis
-- ============================================================================

-- Choose ONE of the following time groupings:

-- DAILY ANALYSIS
-- SELECT 
--     CAST(sale_date AS DATE) as sale_day,
--     ...

-- WEEKLY ANALYSIS
-- SELECT 
--     DATE_TRUNC('week', CAST(sale_date AS DATE)) as sale_week,
--     ...

-- MONTHLY ANALYSIS
SELECT 
    YEAR(CAST(sale_date AS DATE)) as sale_year,
    MONTH(CAST(sale_date AS DATE)) as sale_month,
    -- Optional: product dimensions
    -- product_id,
    -- product_name,
    
    -- Aggregated metrics
    COUNT(*) as transaction_count,
    COUNT(DISTINCT product_id) as unique_products,
    SUM(quantity_sold) as total_quantity,
    ROUND(SUM(quantity_sold * price), 2) as total_revenue,
    ROUND(AVG(quantity_sold * price), 2) as avg_transaction_value,
    
    -- Growth metrics (uncomment if needed)
    -- LAG(SUM(quantity_sold)) OVER (ORDER BY YEAR(CAST(sale_date AS DATE)), MONTH(CAST(sale_date AS DATE))) as prev_month_quantity,
    -- SUM(quantity_sold) - LAG(SUM(quantity_sold)) OVER (ORDER BY YEAR(CAST(sale_date AS DATE)), MONTH(CAST(sale_date AS DATE))) as quantity_change
    
FROM 
    {database_name}.{table_name}
    
WHERE 
    -- Filter to relevant time period
    -- NOTE: For better performance with partitioned tables, use partition columns directly:
    -- WHERE year = 2024 AND month BETWEEN 1 AND 12  (if table is partitioned by year/month)
    -- This enables partition pruning and scans less data.
    -- 
    -- For non-partitioned tables, use date casting:
    CAST(sale_date AS DATE) >= DATE '{start_date}'
    AND CAST(sale_date AS DATE) <= DATE '{end_date}'
    
GROUP BY 
    YEAR(CAST(sale_date AS DATE)),
    MONTH(CAST(sale_date AS DATE))
    -- Add product dimensions if used:
    -- , product_id
    -- , product_name
    
ORDER BY 
    sale_year, 
    sale_month;

-- QUARTERLY ANALYSIS (Alternative)
-- SELECT 
--     YEAR(CAST(sale_date AS DATE)) as sale_year,
--     QUARTER(CAST(sale_date AS DATE)) as sale_quarter,
--     ...

-- YEARLY ANALYSIS (Alternative)
-- SELECT 
--     YEAR(CAST(sale_date AS DATE)) as sale_year,
--     ...

-- ============================================================================
-- USAGE EXAMPLES
-- ============================================================================

-- Example 1: Monthly trends for all of 2024
-- Replace {start_date} with '2024-01-01' and {end_date} with '2024-12-31'

-- Example 2: Compare Q1 vs Q2
-- Use QUARTER grouping and filter for first half of year

-- Example 3: Year-over-year comparison
-- Use yearly grouping and extend date range to include previous year
