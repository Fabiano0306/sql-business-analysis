-- 03. Cohort retention: % of each first-purchase cohort still buying N months later
-- Techniques: self-join on first purchase, date arithmetic, conditional aggregation
WITH first_purchase AS (
    SELECT customer_id, MIN(strftime('%Y-%m', invoice_date)) AS cohort_month
    FROM transactions
    WHERE is_cancellation = 0 AND quantity > 0 AND price > 0
      AND customer_id IS NOT NULL
    GROUP BY customer_id
),
activity AS (
    SELECT DISTINCT t.customer_id,
           f.cohort_month,
           CAST((strftime('%Y', t.invoice_date) - strftime('%Y', f.cohort_month || '-01')) * 12
                + (strftime('%m', t.invoice_date) - strftime('%m', f.cohort_month || '-01'))
                AS INTEGER) AS months_since_first
    FROM transactions t
    JOIN first_purchase f ON f.customer_id = t.customer_id
    WHERE t.is_cancellation = 0 AND t.quantity > 0 AND t.price > 0
)
SELECT cohort_month,
       COUNT(DISTINCT customer_id) AS cohort_size,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN months_since_first = 1 THEN customer_id END)
             / COUNT(DISTINCT customer_id), 1) AS retention_m1_pct,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN months_since_first = 3 THEN customer_id END)
             / COUNT(DISTINCT customer_id), 1) AS retention_m3_pct,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN months_since_first = 6 THEN customer_id END)
             / COUNT(DISTINCT customer_id), 1) AS retention_m6_pct,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN months_since_first = 12 THEN customer_id END)
             / COUNT(DISTINCT customer_id), 1) AS retention_m12_pct
FROM activity
GROUP BY cohort_month
ORDER BY cohort_month;
