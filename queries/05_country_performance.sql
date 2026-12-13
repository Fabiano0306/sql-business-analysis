-- 05. Revenue by country with average order value
-- Techniques: join with per-invoice totals, share-of-total window
WITH invoice_totals AS (
    SELECT invoice, country, SUM(revenue) AS order_value
    FROM transactions
    WHERE is_cancellation = 0 AND quantity > 0 AND price > 0
    GROUP BY invoice, country
)
SELECT country,
       COUNT(*)                                   AS orders,
       ROUND(SUM(order_value), 2)                 AS revenue,
       ROUND(100.0 * SUM(order_value) / SUM(SUM(order_value)) OVER (), 1) AS revenue_share_pct,
       ROUND(AVG(order_value), 2)                 AS avg_order_value
FROM invoice_totals
GROUP BY country
ORDER BY revenue DESC
LIMIT 15;
