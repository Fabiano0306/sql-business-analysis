-- 06. Repeat vs one-time customers and cancellation rate
-- Techniques: CTEs, CASE bucketing, UNION of two business questions
WITH customer_orders AS (
    SELECT customer_id,
           COUNT(DISTINCT invoice) AS orders,
           SUM(revenue)            AS revenue
    FROM transactions
    WHERE is_cancellation = 0 AND quantity > 0 AND price > 0
      AND customer_id IS NOT NULL
    GROUP BY customer_id
)
SELECT CASE WHEN orders = 1 THEN 'One-time' ELSE 'Repeat' END AS customer_type,
       COUNT(*)                                        AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS customer_share_pct,
       ROUND(SUM(revenue), 2)                          AS revenue,
       ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1) AS revenue_share_pct,
       ROUND(AVG(orders), 1)                           AS avg_orders
FROM customer_orders
GROUP BY customer_type

UNION ALL

SELECT 'Cancellations (all rows)',
       COUNT(DISTINCT invoice),
       NULL,
       ROUND(SUM(revenue), 2),
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM transactions), 2),
       NULL
FROM transactions
WHERE is_cancellation = 1;
