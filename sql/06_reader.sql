-- A read-only user that cannot see customer emails
CREATE USER report_reader PASSWORD DISABLE;
GRANT SELECT ON orders, products, sales_report TO report_reader;
GRANT SELECT (customer_id, first_name, last_name, city, state, signup_date)
ON customers TO report_reader;

-- Test it: run these one at a time
SET SESSION AUTHORIZATION 'report_reader';
SELECT first_name FROM customers LIMIT 3; -- works
SELECT email FROM customers LIMIT 3;      -- must be refused
RESET SESSION AUTHORIZATION;
