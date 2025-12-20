-- Product Performance Ranking Template
-- For identifying top/bottom performing products

-- INSTRUCTIONS:
-- 1. Replace {database_name} and {table_name} with your values
-- 2. Choose your ranking metric (revenue, quantity, transaction count)
-- 3. Adjust the number of top/bottom products to return

-- ============================================================================
-- TEMPLATE: Top and Bottom Products by Performance
-- ============================================================================

WITH product_metrics AS (
    SELECT 
        product_id,
        product_name,
        COUNT(*) as transaction_count,
        SUM(quantity_sold) as total_quantity,
        ROUND(SUM(quantity_sold * price), 2) as total_revenue,
        ROUND(AVG(price), 2) as avg_price,
        ROUND(AVG(quantity_sold), 2) as avg_quantity_per_transaction
    FROM 
        {database_name}.{table_name}
    WHERE 
        CAST(sale_date AS DATE) >= DATE '{start_date}'
        AND CAST(sale_date AS DATE) <= DATE '{end_date}'
    GROUP BY 
        product_id,
        product_name
),
ranked_products AS (
    SELECT 
        *,
        -- Choose your ranking metric (uncomment the one you need)
        RANK() OVER (ORDER BY total_revenue DESC) as revenue_rank,
        -- RANK() OVER (ORDER BY total_quantity DESC) as quantity_rank,
        -- RANK() OVER (ORDER BY transaction_count DESC) as transaction_rank,
        -- RANK() OVER (ORDER BY avg_transaction_value DESC) as avg_value_rank,
        
        -- Reverse rank for bottom performers
        RANK() OVER (ORDER BY total_revenue ASC) as revenue_rank_asc
        -- RANK() OVER (ORDER BY total_quantity ASC) as quantity_rank_asc
    FROM 
        product_metrics
    WHERE 
        -- Optional: filter out products with no sales
        -- total_quantity > 0
        total_quantity >= 0  -- Include zero-sale products
)

-- Get top N products
SELECT 
    'Top Performer' as category,
    product_id,
    product_name,
    transaction_count,
    total_quantity,
    total_revenue,
    avg_price,
    avg_quantity_per_transaction,
    revenue_rank as rank
FROM 
    ranked_products
WHERE 
    revenue_rank <= {top_n}  -- Example: 10 for top 10
    
UNION ALL

-- Get bottom N products
SELECT 
    'Bottom Performer' as category,
    product_id,
    product_name,
    transaction_count,
    total_quantity,
    total_revenue,
    avg_price,
    avg_quantity_per_transaction,
    revenue_rank_asc as rank
FROM 
    ranked_products
WHERE 
    revenue_rank_asc <= {bottom_n}  -- Example: 5 for bottom 5
    
ORDER BY 
    category DESC,  -- Top performers first
    rank;

-- ============================================================================
-- ALTERNATIVE: Simple Top N without Bottom
-- ============================================================================

-- Uncomment this section if you only need top performers:
-- SELECT 
--     product_id,
--     product_name,
--     COUNT(*) as transaction_count,
--     SUM(quantity_sold) as total_quantity,
--     ROUND(SUM(quantity_sold * price), 2) as total_revenue,
--     RANK() OVER (ORDER BY SUM(quantity_sold * price) DESC) as revenue_rank
-- FROM 
--     {database_name}.{table_name}
-- WHERE 
--     CAST(sale_date AS DATE) >= DATE '{start_date}'
--     AND CAST(sale_date AS DATE) <= DATE '{end_date}'
-- GROUP BY 
--     product_id,
--     product_name
-- ORDER BY 
--     total_revenue DESC
-- LIMIT {top_n};

-- ============================================================================
-- USAGE EXAMPLES
-- ============================================================================

-- Example 1: Top 10 products by revenue in 2024
-- Set {top_n} = 10, {start_date} = '2024-01-01', {end_date} = '2024-12-31'

-- Example 2: Top 5 and bottom 5 by quantity
-- Change ORDER BY to total_quantity, set {top_n} = 5, {bottom_n} = 5

-- Example 3: Products with zero sales (potential inventory issues)
-- Add WHERE total_quantity = 0 in the final SELECT
