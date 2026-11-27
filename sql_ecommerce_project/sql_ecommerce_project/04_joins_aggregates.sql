-- ============================================================
-- 04 JOINS & AGGREGATES : JOIN, GROUP BY, HAVING, subqueries
-- ============================================================

-- Q8. Order details with customer name and line total
SELECT o.order_id, c.first_name || ' ' || c.last_name AS customer,
       p.product_name, oi.quantity, oi.unit_price,
       oi.quantity * oi.unit_price AS line_total
FROM orders o
JOIN customers   c  ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
JOIN products    p  ON p.product_id  = oi.product_id
ORDER BY o.order_id
LIMIT 20;

-- Q9. Revenue per category (excluding cancelled orders)
SELECT cat.category_name,
       SUM(oi.quantity * oi.unit_price) AS revenue,
       SUM(oi.quantity)                 AS units_sold
FROM order_items oi
JOIN orders     o   ON o.order_id    = oi.order_id AND o.status <> 'Cancelled'
JOIN products   p   ON p.product_id  = oi.product_id
JOIN categories cat ON cat.category_id = p.category_id
GROUP BY cat.category_name
ORDER BY revenue DESC;

-- Q10. Customers who have placed more than 4 orders
SELECT c.customer_id, c.first_name, COUNT(o.order_id) AS order_count
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id
HAVING COUNT(o.order_id) > 4
ORDER BY order_count DESC;

-- Q11. Customers who never ordered (LEFT JOIN + IS NULL)
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- Q12. Products never sold (NOT EXISTS)
SELECT p.product_id, p.product_name
FROM products p
WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.product_id = p.product_id);

-- Q13. Products priced above the average price (subquery)
SELECT product_name, unit_price
FROM products
WHERE unit_price > (SELECT AVG(unit_price) FROM products)
ORDER BY unit_price DESC;

-- Q14. Monthly revenue
SELECT strftime('%Y-%m', o.order_date) AS month,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status <> 'Cancelled'
GROUP BY month
ORDER BY month;

-- Q15. Revenue by state
SELECT c.state, COUNT(DISTINCT o.order_id) AS orders,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id AND o.status <> 'Cancelled'
JOIN order_items oi ON oi.order_id   = o.order_id
GROUP BY c.state
ORDER BY revenue DESC;
