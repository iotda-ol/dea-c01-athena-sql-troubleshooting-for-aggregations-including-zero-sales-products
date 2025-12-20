-- Common Aggregation Patterns
-- Reusable aggregation query patterns for analytics

-- ============================================================================
-- PATTERN 1: Basic Aggregation with Zero Values Included
-- ============================================================================

-- Template: Sum with zero values
-- SELECT 
--     {grouping_column},
--     SUM({measure_column}) as total_{measure}
-- FROM {table_name}
-- GROUP BY {grouping_column};

-- Example:
-- SELECT 
--     product_id,
--     product_name,
--     SUM(quantity_sold) as total_quantity
-- FROM product_sales
-- GROUP BY product_id, product_name;

-- ============================================================================
-- PATTERN 2: Time-Based Aggregation
-- ============================================================================

-- Template: Aggregate by time period
-- SELECT 
--     {time_function}(CAST({date_column} AS DATE)) as period,
--     {grouping_column},
--     SUM({measure_column}) as total_{measure}
-- FROM {table_name}
-- GROUP BY 
--     {time_function}(CAST({date_column} AS DATE)),
--     {grouping_column};

-- Example (by year):
-- SELECT 
--     YEAR(CAST(sale_date AS DATE)) as sale_year,
--     product_id,
--     SUM(quantity_sold) as total_quantity
-- FROM product_sales
-- GROUP BY 
--     YEAR(CAST(sale_date AS DATE)),
--     product_id;

-- ============================================================================
-- PATTERN 3: Aggregation with Filtering (HAVING vs WHERE)
-- ============================================================================

-- Template: Filter aggregated results
-- SELECT 
--     {grouping_column},
--     SUM({measure_column}) as total_{measure},
--     COUNT(*) as record_count
-- FROM {table_name}
-- WHERE {row_level_filter}  -- Applied BEFORE aggregation
-- GROUP BY {grouping_column}
-- HAVING SUM({measure_column}) > {threshold};  -- Applied AFTER aggregation

-- Example:
-- SELECT 
--     product_id,
--     product_name,
--     SUM(quantity_sold) as total_quantity,
--     COUNT(*) as transaction_count
-- FROM product_sales
-- WHERE CAST(sale_date AS DATE) >= DATE '2024-01-01'
-- GROUP BY product_id, product_name
-- HAVING SUM(quantity_sold) >= 0;  -- Includes zero-sale products

-- ============================================================================
-- PATTERN 4: Multiple Aggregations
-- ============================================================================

-- Template: Calculate multiple metrics
-- SELECT 
--     {grouping_column},
--     COUNT(*) as row_count,
--     COUNT(DISTINCT {id_column}) as unique_count,
--     SUM({measure_column_1}) as total_{measure_1},
--     AVG({measure_column_2}) as avg_{measure_2},
--     MIN({measure_column_3}) as min_{measure_3},
--     MAX({measure_column_3}) as max_{measure_3}
-- FROM {table_name}
-- GROUP BY {grouping_column};

-- Example:
-- SELECT 
--     product_id,
--     product_name,
--     COUNT(*) as transaction_count,
--     SUM(quantity_sold) as total_quantity,
--     ROUND(AVG(price), 2) as avg_price,
--     ROUND(SUM(quantity_sold * price), 2) as total_revenue,
--     MIN(CAST(sale_date AS DATE)) as first_sale_date,
--     MAX(CAST(sale_date AS DATE)) as last_sale_date
-- FROM product_sales
-- GROUP BY product_id, product_name;

-- ============================================================================
-- PATTERN 5: Aggregation with CTE for Clarity
-- ============================================================================

-- Template: Multi-step aggregation using CTE
-- WITH filtered_data AS (
--     SELECT * 
--     FROM {table_name}
--     WHERE {filter_condition}
-- ),
-- aggregated_data AS (
--     SELECT 
--         {grouping_column},
--         SUM({measure_column}) as total_{measure}
--     FROM filtered_data
--     GROUP BY {grouping_column}
-- )
-- SELECT * 
-- FROM aggregated_data
-- WHERE total_{measure} > {threshold}
-- ORDER BY total_{measure} DESC;

-- ============================================================================
-- PATTERN 6: Aggregation with Window Functions
-- ============================================================================

-- Template: Running totals and rankings
-- SELECT 
--     {grouping_column},
--     {measure_column},
--     SUM({measure_column}) OVER (
--         PARTITION BY {partition_column} 
--         ORDER BY {order_column}
--     ) as running_total,
--     RANK() OVER (
--         PARTITION BY {partition_column}
--         ORDER BY {measure_column} DESC
--     ) as rank
-- FROM {table_name};

-- Example:
-- SELECT 
--     product_id,
--     product_name,
--     CAST(sale_date AS DATE) as date,
--     quantity_sold,
--     SUM(quantity_sold) OVER (
--         PARTITION BY product_id 
--         ORDER BY CAST(sale_date AS DATE)
--     ) as running_total_quantity,
--     RANK() OVER (
--         ORDER BY quantity_sold DESC
--     ) as quantity_rank
-- FROM product_sales
-- ORDER BY product_id, sale_date;

-- ============================================================================
-- PATTERN 7: Conditional Aggregation
-- ============================================================================

-- Template: Count/sum based on conditions
-- SELECT 
--     {grouping_column},
--     COUNT(*) as total_records,
--     SUM(CASE WHEN {condition_1} THEN {measure_column} ELSE 0 END) as {metric_1},
--     SUM(CASE WHEN {condition_2} THEN {measure_column} ELSE 0 END) as {metric_2},
--     SUM(CASE WHEN {condition_3} THEN 1 ELSE 0 END) as {count_metric}
-- FROM {table_name}
-- GROUP BY {grouping_column};

-- Example:
-- SELECT 
--     product_id,
--     product_name,
--     COUNT(*) as total_transactions,
--     SUM(CASE WHEN quantity_sold > 0 THEN quantity_sold ELSE 0 END) as positive_sales,
--     SUM(CASE WHEN quantity_sold = 0 THEN 1 ELSE 0 END) as zero_sale_count,
--     SUM(quantity_sold * price) as total_revenue
-- FROM product_sales
-- GROUP BY product_id, product_name;
