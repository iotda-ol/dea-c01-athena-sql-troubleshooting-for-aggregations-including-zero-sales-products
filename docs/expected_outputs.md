# Expected Query Outputs

This document shows the expected results for each query to help you understand the differences between correct and incorrect approaches.

## Incorrect Query Output (01_incorrect_query.sql)

When running the incorrect query, products with **only zero sales** will be **excluded** from results:

```
product_id | product_name      | total_quantity | total_revenue
-----------|-------------------|----------------|---------------
101        | Laptop            | 30             | 26999.70
102        | Mouse             | 75             | 2249.25
103        | Keyboard          | 49             | 3919.51
104        | Monitor           | 18             | 6299.82
105        | Webcam            | 5              | 449.95
106        | Headphones        | 7              | 1049.93
107        | USB Hub           | 3              | 119.97
```

**Missing products**: 108 (Docking Station) and 109 (Cable) - both have only zero-sale transactions and are filtered out by the WHERE clause.

## Correct Query Output (02_correct_query.sql)

When running the correct query, **all products** appear in results:

```
product_id | product_name      | sale_year | total_quantity | total_revenue
-----------|-------------------|-----------|----------------|---------------
101        | Laptop            | 2024      | 30             | 26999.70
102        | Mouse             | 2024      | 75             | 2249.25
103        | Keyboard          | 2024      | 49             | 3919.51
104        | Monitor           | 2024      | 18             | 6299.82
105        | Webcam            | 2024      | 5              | 449.95
106        | Headphones        | 2024      | 7              | 1049.93
107        | USB Hub           | 2024      | 3              | 119.97
108        | Docking Station   | 2024      | 0              | 0.00
109        | Cable             | 2024      | 0              | 0.00
```

**Key difference**: Products 108 and 109 now appear with zero quantities and revenue.

## Analysis

### What the Data Shows

From the sample data (product_sales.csv):
- **Products with mixed sales**: 101-107 have both zero and non-zero sale transactions
- **Products with only zero sales**: 108 (Docking Station) and 109 (Cable) have only quantity_sold = 0

### Why This Matters

In real-world analytics:
1. **Inventory management**: You need to see products that aren't selling
2. **Performance tracking**: Zero-sale products indicate potential issues
3. **Complete reporting**: Stakeholders expect all products in inventory reports
4. **DEA-C01 best practices**: Accurate aggregations require including all relevant data

### Key Takeaways

1. **WHERE clause** filters rows **before** aggregation
2. **HAVING clause** filters results **after** aggregation
3. Using `quantity_sold > 0` in WHERE removes zero-sale transactions
4. For complete aggregations, avoid filtering in WHERE when you need all products
