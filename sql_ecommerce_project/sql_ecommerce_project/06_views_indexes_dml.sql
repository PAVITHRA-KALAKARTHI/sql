-- ============================================================
-- 06 VIEWS, DML, TRANSACTIONS
-- ============================================================

-- View: order totals
CREATE VIEW IF NOT EXISTS vw_order_totals AS
SELECT o.order_id, o.customer_id, o.order_date, o.status,
       SUM(oi.quantity * oi.unit_price) AS order_total
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id;

-- View: customer summary
CREATE VIEW IF NOT EXISTS vw_customer_summary AS
SELECT c.customer_id, c.first_name || ' ' || c.last_name AS customer_name, c.city,
       COUNT(t.order_id) AS orders,
       ROUND(COALESCE(SUM(t.order_total),0),2) AS total_spent
FROM customers c
LEFT JOIN vw_order_totals t ON t.customer_id = c.customer_id AND t.status <> 'Cancelled'
GROUP BY c.customer_id;

SELECT * FROM vw_customer_summary ORDER BY total_spent DESC LIMIT 10;

-- DML examples inside a transaction (rolled back so data stays intact)
BEGIN TRANSACTION;
  UPDATE products SET unit_price = ROUND(unit_price * 1.05, 2) WHERE category_id = 1;  -- 5% hike on Electronics
  UPDATE products SET stock_qty = stock_qty + 50 WHERE stock_qty < 40;                 -- restock
  DELETE FROM orders WHERE status = 'Cancelled' AND order_id NOT IN (SELECT order_id FROM order_items);
  SELECT product_name, unit_price FROM products WHERE category_id = 1;
ROLLBACK;  -- change to COMMIT to keep changes

-- Query plan check (index usage)
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE customer_id = 5;
