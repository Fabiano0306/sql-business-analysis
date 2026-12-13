# SQL Business Analysis — E-commerce Revenue, RFM & Retention

> **PT-BR:** Análise de negócio em SQL sobre **1,03 milhão de transações reais** de um e-commerce britânico (2009–2011): receita mensal e sazonalidade, segmentação de clientes RFM, retenção por coorte, Pareto de produtos e desempenho por país — usando CTEs, window functions (`LAG`, `NTILE`, somas acumuladas), joins e agregações condicionais.

Six business questions answered **in SQL** (SQLite dialect, portable to PostgreSQL/BigQuery with minor date-function changes) over the UCI *Online Retail II* dataset: 1,033,036 transaction rows, 53,628 invoices, 5,942 identified customers, 43 countries, Dec 2009 – Dec 2011.

## Key findings

| Question | Answer |
|---|---|
| When does revenue peak? | **November** both years (£1.46M in 2010, £1.50M in 2011) — pre-Christmas wholesale seasonality, followed by a sharp December drop |
| Who drives revenue? | **RFM "Champions"** (25% of identified customers, avg 15.6 orders) generate **69.6%** of identified-customer revenue |
| Do customers come back? | **72.4%** of identified customers are repeat buyers and account for **96.8%** of identified revenue; one-time buyers are 27.6% of customers but only 3.2% of revenue |
| Retention by cohort | The Dec/2009 cohort still had **37.6%** active 12 months later; later cohorts retain ~13–25% at month 12 |
| Product concentration | Top 100 of ~4,917 products = **29.3%** of revenue; top 500 = **63.0%** — a long-tail catalog, not a winner-take-all one |
| Geography | UK = **85.0%** of revenue, but Netherlands avg order (£2,430) is 5× the UK's (£477) — international orders are wholesale-sized |
| Cancellations | 1.85% of rows, **−£1.46M** reversed revenue |

![Monthly revenue](images/monthly_revenue.png)
![RFM segments](images/rfm_segments.png)
![Product Pareto](images/product_pareto.png)

## Queries

| File | Business question | SQL techniques |
|---|---|---|
| [`queries/01_monthly_revenue.sql`](queries/01_monthly_revenue.sql) | Monthly revenue, growth, cumulative | CTE, `LAG`, window `SUM` |
| [`queries/02_rfm_segmentation.sql`](queries/02_rfm_segmentation.sql) | Which customer segments matter? | CTEs, `NTILE` quintiles, `CASE` |
| [`queries/03_cohort_retention.sql`](queries/03_cohort_retention.sql) | Do cohorts keep buying? | Self-join on first purchase, date math, conditional aggregation |
| [`queries/04_product_pareto.sql`](queries/04_product_pareto.sql) | How concentrated is product revenue? | `ROW_NUMBER`, cumulative share window |
| [`queries/05_country_performance.sql`](queries/05_country_performance.sql) | Revenue and ticket by country | Join with per-invoice totals, share window |
| [`queries/06_customer_behavior.sql`](queries/06_customer_behavior.sql) | Repeat vs one-time; cancellations | `CASE` bucketing, `UNION ALL` |

## Data quality notes (found while exploring)

- **22.8% of rows have no `customer_id`** — customer-level analysis (RFM, cohorts) covers identified customers only, stated explicitly in each query.
- Non-product stock codes (`M` = Manual, `POST`/`DOT` = postage, fees) rank among "top products" if not excluded — query 04 filters them out.
- Cancellations are invoices starting with `C`, with negative quantities; valid-sales queries require `is_cancellation = 0 AND quantity > 0 AND price > 0`.
- Duplicate rows removed at load (1,067,371 → 1,033,036).

## How to run

```bash
pip install -r requirements.txt
python src/build_db.py     # downloads UCI dataset, builds data/retail.db
python src/run_queries.py  # runs queries/*.sql, saves results/*.csv
```

Or open `data/retail.db` in DB Browser for SQLite / DBeaver and run any file in `queries/` directly.

## Structure

```
queries/   6 commented SQL analyses
src/       build_db.py (download + clean + load), run_queries.py
results/   CSV output of every query
images/    charts built from the query results
data/      SOURCE.md (dataset credit); raw data not redistributed
```

## Author

**Fabiano Costa** — aspiring Data Scientist, postgraduate student in Data Science & AI.
[GitHub](https://github.com/Fabiano0306) · [LinkedIn](https://www.linkedin.com/in/fabiano-costa-dev) · [Portfolio](https://fabianocostadev2026.netlify.app)

Dataset: Chen, D. (2015). *Online Retail II*. UCI Machine Learning Repository. https://doi.org/10.24432/C5CG6D
