-- Saved result: sales per month and category
CREATE MATERIALIZED VIEW sales_report AS
SELECT DATE_TRUNC('month', o.order_date) AS month,
       p.category,
       SUM(o.quantity * p.price) AS revenue
FROM orders o
JOIN products p ON p.product_id = o.product_id
WHERE o.status <> 'cancelled'
GROUP BY 1, 2;

-- Export it to S3 as one CSV file
UNLOAD ('SELECT * FROM sales_report ORDER BY month, category')
TO 's3://redshift-retail-poc-482166/reports/sales_'
IAM_ROLE default
CSV HEADER PARALLEL OFF ALLOWOVERWRITE;
