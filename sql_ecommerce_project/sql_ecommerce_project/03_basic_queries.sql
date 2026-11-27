-- ============================================================
-- 03 BASIC QUERIES : SELECT, WHERE, ORDER BY, LIMIT, DISTINCT, LIKE
-- ============================================================

-- Q1. All customers from Tamil Nadu
SELECT customer_id, first_name, last_name, city
FROM customers
WHERE state = 'Tamil Nadu'
ORDER BY city, first_name;

-- Q2. Top 5 most expensive products
SELECT product_name, unit_price
FROM products
ORDER BY unit_price DESC
LIMIT 5;

-- Q3. Products priced between 500 and 1500
SELECT product_name, unit_price
FROM products
WHERE unit_price BETWEEN 500 AND 1500;

-- Q4. Customers whose email starts with 'a'
SELECT first_name, email FROM customers WHERE email LIKE 'a%';

-- Q5. Distinct cities where customers live
SELECT DISTINCT city FROM customers ORDER BY city;

-- Q6. Low-stock products (fewer than 40 units)
SELECT product_name, stock_qty FROM products WHERE stock_qty < 40 ORDER BY stock_qty;

-- Q7. Cancelled orders in 2025
SELECT * FROM orders
WHERE status = 'Cancelled' AND order_date >= '2025-01-01' AND order_date < '2026-01-01';
