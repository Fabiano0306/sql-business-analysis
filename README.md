# Análise de Negócio em SQL — Receita, RFM e Retenção de E-commerce

**[English version](README.en.md)** · Português (Brasil)

Seis perguntas de negócio respondidas **em SQL** (dialeto SQLite, portável para PostgreSQL/BigQuery com ajustes mínimos nas funções de data) sobre o dataset *Online Retail II* da UCI: 1.033.036 linhas de transações, 53.628 pedidos, 5.942 clientes identificados, 43 países, dez/2009 – dez/2011.

## Principais achados

| Pergunta | Resposta |
|---|---|
| Quando a receita atinge o pico? | **Novembro** nos dois anos (£1,46M em 2010, £1,50M em 2011) — sazonalidade de atacado pré-Natal, seguida de queda forte em dezembro |
| Quem gera a receita? | Os **"Champions" do RFM** (25% dos clientes identificados, média de 15,6 pedidos) geram **69,6%** da receita de clientes identificados |
| Cliente volta a comprar? | **72,4%** dos clientes identificados são recorrentes e respondem por **96,8%** da receita identificada; quem compra uma vez só é 27,6% dos clientes, mas apenas 3,2% da receita |
| Retenção por coorte | A coorte de dez/2009 ainda tinha **37,6%** ativa 12 meses depois; coortes posteriores retêm ~13–25% no mês 12 |
| Concentração de produtos | Top 100 de ~4.917 produtos = **29,3%** da receita; top 500 = **63,0%** — catálogo de cauda longa, não de vencedor único |
| Geografia | Reino Unido = **85,0%** da receita, mas o ticket médio da Holanda (£2.430) é 5× o britânico (£477) — pedidos internacionais são tamanho atacado |
| Cancelamentos | 1,85% das linhas, **−£1,46M** de receita revertida |

![Receita mensal](images/monthly_revenue.png)
![Segmentos RFM](images/rfm_segments.png)
![Pareto de produtos](images/product_pareto.png)

## Consultas

| Arquivo | Pergunta de negócio | Técnicas SQL |
|---|---|---|
| [`queries/01_monthly_revenue.sql`](queries/01_monthly_revenue.sql) | Receita mensal, crescimento e acumulado | CTE, `LAG`, `SUM` em janela |
| [`queries/02_rfm_segmentation.sql`](queries/02_rfm_segmentation.sql) | Quais segmentos de cliente importam? | CTEs, quintis com `NTILE`, `CASE` |
| [`queries/03_cohort_retention.sql`](queries/03_cohort_retention.sql) | As coortes continuam comprando? | Self-join na primeira compra, aritmética de datas, agregação condicional |
| [`queries/04_product_pareto.sql`](queries/04_product_pareto.sql) | Quão concentrada é a receita por produto? | `ROW_NUMBER`, participação acumulada em janela |
| [`queries/05_country_performance.sql`](queries/05_country_performance.sql) | Receita e ticket por país | Join com totais por pedido, janela de participação |
| [`queries/06_customer_behavior.sql`](queries/06_customer_behavior.sql) | Recorrente vs. compra única; cancelamentos | Buckets com `CASE`, `UNION ALL` |

## Notas de qualidade de dados (encontradas explorando)

- **22,8% das linhas não têm `customer_id`** — análises por cliente (RFM, coortes) cobrem só clientes identificados, dito explicitamente em cada consulta.
- Códigos que não são produto (`M` = ajuste manual, `POST`/`DOT` = frete, taxas) aparecem entre os "top produtos" se não forem excluídos — a consulta 04 filtra.
- Cancelamentos são pedidos começando com `C`, com quantidades negativas; consultas de venda válida exigem `is_cancellation = 0 AND quantity > 0 AND price > 0`.
- Linhas duplicadas removidas na carga (1.067.371 → 1.033.036).

## Como executar

```bash
pip install -r requirements.txt
python src/build_db.py     # baixa o dataset da UCI, monta data/retail.db
python src/run_queries.py  # roda queries/*.sql, salva results/*.csv
```

Ou abra `data/retail.db` no DB Browser for SQLite / DBeaver e rode qualquer arquivo de `queries/` direto.

## Estrutura

```
queries/   6 análises SQL comentadas
src/       build_db.py (download + limpeza + carga), run_queries.py
results/   saída CSV de cada consulta
images/    gráficos construídos a partir dos resultados
data/      SOURCE.md (crédito do dataset); dados brutos não redistribuídos
```

## Autor

**Fabiano Costa** — cientista de dados em formação, pós-graduando em Ciência de Dados & IA.
[GitHub](https://github.com/Fabiano0306) · [LinkedIn](https://www.linkedin.com/in/fabiano-costa-dev) · [Portfólio](https://fabianocostadev2026.netlify.app)

Dataset: Chen, D. (2015). *Online Retail II*. UCI Machine Learning Repository. https://doi.org/10.24432/C5CG6D
