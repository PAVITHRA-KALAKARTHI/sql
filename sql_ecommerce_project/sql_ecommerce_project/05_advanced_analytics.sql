-- ============================================================
-- 05 ADVANCED : CTEs, window functions, CASE, running totals
-- ============================================================

-- Q16. Top 3 products by revenue within each category (RANK)
WITH product_rev AS (
    SELECT p.category_id, p.product_name,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN products p ON p.product_id = oi.product_id
    JOIN orders   o ON o.order_id   = oi.order_id AND o.status <> 'Cancelled'
    GROUP BY p.product_id
), ranked AS (
    SELECT *, RANK() OVER (PARTITION BY category_id ORDER BY revenue DESC) AS rnk
    FROM product_rev
)
SELECT cat.category_name, r.product_name, r.revenue, r.rnk
FROM ranked r
JOIN categories cat ON cat.category_id = r.category_id
WHERE r.rnk <= 3
ORDER BY cat.category_name, r.rnk;

-- Q17. Running total of monthly revenue
WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_date) AS month,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status <> 'Cancelled'
    GROUP BY month
)
SELECT month, revenue,
       SUM(revenue) OVER (ORDER BY month) AS running_total
FROM monthly;

-- Q18. Month-over-month growth % (LAG)
WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_date) AS month,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status <> 'Cancelled'
    GROUP BY month
)
SELECT month, revenue,
       LAG(revenue) OVER (ORDER BY month) AS prev_revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS growth_pct
FROM monthly;

-- Q19. Customer segmentation by lifetime spend (CASE + NTILE)
WITH spend AS (
    SELECT c.customer_id, c.first_name,
           COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_spent
    FROM customers c
    LEFT JOIN orders o       ON o.customer_id = c.customer_id AND o.status <> 'Cancelled'
    LEFT JOIN order_items oi ON oi.order_id   = o.order_id
    GROUP BY c.customer_id
)
SELECT customer_id, first_name, total_spent,
       CASE WHEN total_spent >= 20000 THEN 'Gold'
            WHEN total_spent >= 8000  THEN 'Silver'
            WHEN total_spent > 0      THEN 'Bronze'
            ELSE 'Inactive' END AS segment,
       NTILE(4) OVER (ORDER BY total_spent DESC) AS spend_quartile
FROM spend
ORDER BY total_spent DESC;

-- Q20. Each customer's first and latest order (ROW_NUMBER)
WITH numbered AS (
    SELECT customer_id, order_id, order_date,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date ASC)  AS first_rn,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS last_rn
    FROM orders
)
SELECT customer_id,
       MAX(CASE WHEN first_rn = 1 THEN order_date END) AS first_order,
       MAX(CASE WHEN last_rn  = 1 THEN order_date END) AS latest_order
FROM numbered
GROUP BY customer_id;

-- Q21. Frequently bought together product pairs (self join)
SELECT p1.product_name AS product_a, p2.product_name AS product_b, COUNT(*) AS times_together
FROM order_items a
JOIN order_items b ON a.order_id = b.order_id AND a.product_id < b.product_id
JOIN products p1 ON p1.product_id = a.product_id
JOIN products p2 ON p2.product_id = b.product_id
GROUP BY a.product_id, b.product_id
ORDER BY times_together DESC
LIMIT 10;

-- Q22. Average order value and order status distribution
SELECT status, COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_orders
FROM orders
GROUP BY status;
