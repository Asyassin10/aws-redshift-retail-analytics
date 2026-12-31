-- Run once: running COPY again loads the same rows twice.
COPY customers FROM 's3://redshift-retail-poc-482166/customers/' IAM_ROLE default CSV IGNOREHEADER 1;
COPY products  FROM 's3://redshift-retail-poc-482166/products/'  IAM_ROLE default CSV IGNOREHEADER 1;
COPY orders    FROM 's3://redshift-retail-poc-482166/orders/'    IAM_ROLE default CSV IGNOREHEADER 1;

-- Expected: 500, 20, 5000
SELECT 'customers' AS table_name, COUNT(*) FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders;
