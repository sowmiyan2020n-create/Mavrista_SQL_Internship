/* Task 2: E-Commerce Order Management Database (SQL Server 2014+) */

IF DB_ID('EcommerceDB') IS NULL CREATE DATABASE EcommerceDB;
GO
USE EcommerceDB;
GO

IF OBJECT_ID('order_items', 'U') IS NOT NULL DROP TABLE order_items;
IF OBJECT_ID('orders', 'U') IS NOT NULL DROP TABLE orders;
IF OBJECT_ID('products', 'U') IS NOT NULL DROP TABLE products;
IF OBJECT_ID('customers', 'U') IS NOT NULL DROP TABLE customers;
GO

/* ---------- Tables ---------- */
CREATE TABLE customers (
    customer_id   INT IDENTITY PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    city          VARCHAR(50)  NOT NULL
);

CREATE TABLE products (
    product_id   INT IDENTITY PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price        DECIMAL(10,2) NOT NULL CHECK (price > 0)
);

CREATE TABLE orders (
    order_id    INT IDENTITY PRIMARY KEY,
    customer_id INT  NOT NULL REFERENCES customers(customer_id),
    order_date  DATE NOT NULL
);

CREATE TABLE order_items (
    order_id   INT NOT NULL REFERENCES orders(order_id),
    product_id INT NOT NULL REFERENCES products(product_id),
    quantity   INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price > 0),
    PRIMARY KEY (order_id, product_id)
);
GO

/* ---------- Sample data ---------- */
INSERT INTO customers (customer_name, email, city) VALUES
('Arun Kumar', 'arun@example.com', 'Theni'),
('Priya Devi', 'priya@example.com', 'Madurai'),
('Karthik Raja', 'karthik@example.com', 'Dindigul'),
('Meena Lakshmi', 'meena@example.com', 'Chennai'),
('Suresh Babu', 'suresh@example.com', 'Coimbatore'),
('Divya Sri', 'divya@example.com', 'Trichy');

INSERT INTO products (product_name, price) VALUES
('Wireless Mouse', 499),
('Keyboard', 899),
('USB Cable', 149),
('Headphones', 1299),
('Laptop Stand', 799),
('Pen Drive 32GB', 399),
('Webcam', 1599);

INSERT INTO orders (customer_id, order_date) VALUES
(1, '2026-10-05'),
(2, '2026-10-12'),
(1, '2026-10-28'),
(3, '2026-11-03'),
(4, '2026-11-15'),
(2, '2026-11-21'),
(5, '2026-12-01'),
(1, '2026-12-08');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 2, 499),
(1, 3, 3, 149),
(2, 4, 1, 1299),
(2, 6, 2, 399),
(3, 2, 1, 899),
(3, 5, 1, 799),
(4, 1, 1, 499),
(4, 3, 5, 149),
(5, 4, 2, 1299),
(6, 2, 1, 899),
(6, 3, 2, 149),
(7, 1, 3, 499),
(7, 6, 1, 399),
(8, 4, 1, 1299),
(8, 3, 1, 149);
GO

/* ---------- JOIN queries ---------- */
-- Customer order history
SELECT c.customer_name, o.order_id, o.order_date, p.product_name,
       i.quantity, i.quantity * i.unit_price AS amount
FROM customers c
INNER JOIN orders o      ON o.customer_id = c.customer_id
INNER JOIN order_items i ON i.order_id = o.order_id
INNER JOIN products p    ON p.product_id = i.product_id
ORDER BY c.customer_name, o.order_date;

-- Product sales totals (LEFT JOIN keeps unsold products)
SELECT p.product_name,
       COALESCE(SUM(i.quantity), 0) AS units_sold,
       COALESCE(SUM(i.quantity * i.unit_price), 0) AS sales_total
FROM products p
LEFT JOIN order_items i ON i.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY sales_total DESC;

/* ---------- Aggregate queries ---------- */
-- Total revenue
SELECT SUM(quantity * unit_price) AS total_revenue FROM order_items;

-- Top 3 customers
SELECT TOP 3 c.customer_name, COUNT(DISTINCT o.order_id) AS total_orders,
       SUM(i.quantity * i.unit_price) AS total_spent
FROM customers c
JOIN orders o      ON o.customer_id = c.customer_id
JOIN order_items i ON i.order_id = o.order_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;

-- Best-selling products (HAVING)
SELECT p.product_name, SUM(i.quantity) AS units_sold
FROM products p
JOIN order_items i ON i.product_id = p.product_id
GROUP BY p.product_id, p.product_name
HAVING SUM(i.quantity) >= 3
ORDER BY units_sold DESC;

-- Average order value
SELECT CAST(AVG(order_total) AS DECIMAL(10,2)) AS average_order_value
FROM (SELECT order_id, SUM(quantity * unit_price) AS order_total
      FROM order_items GROUP BY order_id) AS t;
GO