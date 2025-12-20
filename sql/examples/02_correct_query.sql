-- CORRECT QUERY: Fixed version that includes products with zero sales
-- Solution: Extract year in SELECT/GROUP BY instead of WHERE clause
-- This ensures all products are included, even those with zero sales

SELECT 
    product_id,
    product_name,
    YEAR(CAST(sale_date AS DATE)) as sale_year,
    SUM(quantity_sold) as total_quantity,
    ROUND(SUM(quantity_sold * price), 2) as total_revenue
FROM 
    product_sales
GROUP BY 
    product_id, 
    product_name,
    YEAR(CAST(sale_date AS DATE))
HAVING 
    YEAR(CAST(sale_date AS DATE)) = 2024  -- Filter AFTER aggregation using HAVING
ORDER BY 
    product_id;

-- WHY THIS WORKS:
-- 1. Year extraction happens in SELECT and GROUP BY clauses
-- 2. HAVING clause filters aggregated results, not individual rows
-- 3. All products with transactions in 2024 appear, regardless of quantity_sold
-- 4. Products with zero sales are properly included in the aggregation
