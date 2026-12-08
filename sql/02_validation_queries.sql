-- Post-ETL QA Validation Checks for dbo.Orders
USE QA_ETL_Demo;
GO

-- 1. Verify expected valid row count (12 source rows - 2 invalid rows = 10 loaded)
SELECT COUNT(*) AS loaded_row_count FROM dbo.Orders;

-- 2. Verify zero NULL or blank emails leaked into target table
SELECT COUNT(*) AS null_or_blank_emails
FROM dbo.Orders
WHERE customer_email IS NULL OR LTRIM(RTRIM(customer_email)) = '';

-- 3. Verify zero negative or zero order amounts leaked into target table
SELECT COUNT(*) AS invalid_amounts
FROM dbo.Orders
WHERE order_amount <= 0;

-- 4. Verify no duplicate order_id values
SELECT order_id, COUNT(*) AS occurrences
FROM dbo.Orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 5. Verify total revenue sum for valid rows (Expected: 1702.74)
SELECT SUM(order_amount) AS total_valid_revenue
FROM dbo.Orders;
