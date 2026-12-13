-- 04. Product Pareto: how concentrated is revenue among products?
-- Techniques: window SUM for cumulative share, ROW_NUMBER ranking
WITH product_revenue AS (
    SELECT stock_code,
           MAX(description)        AS description,
           SUM(quantity)           AS units_sold,
           ROUND(SUM(revenue), 2)  AS revenue
    FROM transactions
    WHERE is_cancellation = 0 AND quantity > 0 AND price > 0
      -- exclude non-product codes (manual adjustments, postage, fees)
      AND stock_code NOT IN ('M','DOT','POST','BANK CHARGES','PADS','AMAZONFEE','CRUK','D','S')
    GROUP BY stock_code
),
ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (ORDER BY revenue DESC) AS rn,
           COUNT(*) OVER ()                          AS total_products,
           ROUND(100.0 * SUM(revenue) OVER (ORDER BY revenue DESC)
                 / SUM(revenue) OVER (), 1)          AS cumulative_revenue_pct
    FROM product_revenue
)
SELECT rn AS rank, stock_code, description, units_sold, revenue, cumulative_revenue_pct
FROM ranked
WHERE rn <= 20 OR rn IN (50, 100, 200, 500, 1000)
ORDER BY rn;
