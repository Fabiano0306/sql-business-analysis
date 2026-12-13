-- 01. Monthly revenue, month-over-month growth and running total
-- Techniques: CTE, LAG window function, cumulative SUM window
WITH monthly AS (
    SELECT strftime('%Y-%m', invoice_date) AS month,
           COUNT(DISTINCT invoice)          AS orders,
           COUNT(DISTINCT customer_id)      AS customers,
           ROUND(SUM(revenue), 2)           AS revenue
    FROM transactions
    WHERE is_cancellation = 0 AND quantity > 0 AND price > 0
    GROUP BY month
)
SELECT month,
       orders,
       customers,
       revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2)  AS cumulative_revenue
FROM monthly
ORDER BY month;
