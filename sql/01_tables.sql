CREATE TABLE customers (
  customer_id VARCHAR(5),
  first_name  VARCHAR(50),
  last_name   VARCHAR(50),
  email       VARCHAR(100),
  city        VARCHAR(50),
  state       CHAR(2),
  signup_date DATE
) DISTSTYLE ALL;

CREATE TABLE products (
  product_id   VARCHAR(4),
  product_name VARCHAR(50),
  category     VARCHAR(30),
  price        DECIMAL(10,2)
) DISTSTYLE ALL;

CREATE TABLE orders (
  order_id    VARCHAR(6),
  customer_id VARCHAR(5),
  product_id  VARCHAR(4),
  quantity    INT,
  order_date  DATE,
  status      VARCHAR(10)
) DISTKEY (customer_id) SORTKEY (order_date);
