-- INCORRECT QUERY: This query demonstrates the common mistake
-- Problem: WHERE clause filters BEFORE aggregation, excluding products with zero sales
-- Issue: YEAR() function in WHERE clause causes products with quantity_sold = 0 to be excluded

SELECT 
    product_id,
    product_name,
    SUM(quantity_sold) as total_quantity,
    ROUND(SUM(quantity_sold * price), 2) as total_revenue
FROM 
    product_sales
WHERE 
    YEAR(CAST(sale_date AS DATE)) = 2024  -- This filters rows before aggregation
    AND quantity_sold > 0                  -- This excludes zero-sale products
GROUP BY 
    product_id, 
    product_name
ORDER BY 
    product_id;

-- WHAT'S WRONG:
-- 1. The WHERE clause applies YEAR() function before GROUP BY
-- 2. Products that only have zero sales in 2024 won't appear in results
-- 3. WHERE filters individual rows, not aggregated results
-- 4. The condition "quantity_sold > 0" explicitly excludes zero-sale transactions
