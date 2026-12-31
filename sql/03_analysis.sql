-- Top products (revenue leaves out cancelled orders)
SELECT p.product_name, SUM(o.quantity * p.price) AS revenue
FROM orders o
JOIN products p ON p.product_id = o.product_id
WHERE o.status <> 'cancelled'
GROUP BY p.product_name
ORDER BY revenue DESC
LIMIT 5;

-- Revenue by city
SELECT c.city, SUM(o.quantity * p.price) AS revenue
FROM orders o
JOIN products p ON p.product_id = o.product_id
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status <> 'cancelled'
GROUP BY c.city
ORDER BY revenue DESC;

-- Top 10 customers
SELECT c.customer_id, c.first_name, c.last_name, SUM(o.quantity * p.price) AS revenue
FROM orders o
JOIN products p ON p.product_id = o.product_id
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status <> 'cancelled'
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY revenue DESC
LIMIT 10;

-- Orders by status
SELECT status, COUNT(*) AS total
FROM orders
GROUP BY status
ORDER BY total DESC;
