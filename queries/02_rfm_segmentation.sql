-- 02. RFM customer segmentation (Recency, Frequency, Monetary)
-- Techniques: CTEs, NTILE quintiles, CASE segmentation
WITH customer_metrics AS (
    SELECT customer_id,
           CAST(julianday((SELECT MAX(invoice_date) FROM transactions))
                - julianday(MAX(invoice_date)) AS INTEGER) AS recency_days,
           COUNT(DISTINCT invoice) AS frequency,
           ROUND(SUM(revenue), 2)  AS monetary
    FROM transactions
    WHERE is_cancellation = 0 AND quantity > 0 AND price > 0
      AND customer_id IS NOT NULL
    GROUP BY customer_id
),
scored AS (
    SELECT *,
           NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
           NTILE(5) OVER (ORDER BY frequency)         AS f_score,
           NTILE(5) OVER (ORDER BY monetary)          AS m_score
    FROM customer_metrics
),
segmented AS (
    SELECT *,
           CASE
               WHEN r_score >= 4 AND f_score >= 4 THEN 'Champions'
               WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal'
               WHEN r_score >= 4 AND f_score <= 2 THEN 'New / Promising'
               WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
               WHEN r_score = 1 AND f_score <= 2  THEN 'Lost'
               ELSE 'Regular'
           END AS segment
    FROM scored
)
SELECT segment,
       COUNT(*)                              AS customers,
       ROUND(AVG(recency_days), 0)           AS avg_recency_days,
       ROUND(AVG(frequency), 1)              AS avg_orders,
       ROUND(AVG(monetary), 2)               AS avg_spend,
       ROUND(SUM(monetary), 2)               AS total_revenue,
       ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS revenue_share_pct
FROM segmented
GROUP BY segment
ORDER BY total_revenue DESC;
