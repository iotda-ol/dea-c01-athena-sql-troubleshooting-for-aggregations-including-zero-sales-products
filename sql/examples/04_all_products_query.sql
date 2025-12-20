-- QUERY TO VIEW ALL PRODUCTS (for verification)
-- This shows all products including those with zero sales

SELECT 
    product_id,
    product_name,
    sale_date,
    quantity_sold,
    price,
    YEAR(CAST(sale_date AS DATE)) as sale_year
FROM 
    product_sales
ORDER BY 
    sale_date, product_id;

-- Use this query to verify which products have zero sales
-- Expected: Products 105, 106, 107, 108, 109 should have records with quantity_sold = 0
