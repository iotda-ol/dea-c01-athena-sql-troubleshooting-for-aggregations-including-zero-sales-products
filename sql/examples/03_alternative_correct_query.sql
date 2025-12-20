-- ALTERNATIVE CORRECT QUERY: Using subquery or CTE
-- Another approach: Filter in a way that doesn't exclude zero-sale products

WITH yearly_sales AS (
    SELECT 
        product_id,
        product_name,
        YEAR(CAST(sale_date AS DATE)) as sale_year,
        quantity_sold,
        price
    FROM 
        product_sales
    WHERE 
        YEAR(CAST(sale_date AS DATE)) = 2024  -- Filter for year first
)
SELECT 
    product_id,
    product_name,
    sale_year,
    SUM(quantity_sold) as total_quantity,
    ROUND(SUM(quantity_sold * price), 2) as total_revenue
FROM 
    yearly_sales
GROUP BY 
    product_id, 
    product_name,
    sale_year
ORDER BY 
    product_id;

-- WHY THIS ALSO WORKS:
-- 1. CTE filters by year without excluding zero-quantity rows
-- 2. Aggregation happens on all rows from the CTE
-- 3. Products with zero sales are preserved through the pipeline
-- 4. Cleaner separation of filtering and aggregation logic
