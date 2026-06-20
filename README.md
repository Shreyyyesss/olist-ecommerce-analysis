# Olist E-Commerce Analysis (SQL + Python)

Customer, order, and revenue analysis on the Brazilian E-Commerce
Public Dataset by Olist (~100K orders, Oct 2016–Sep 2018), built to
answer three business questions: What are our core KPIs? Who are our
most valuable customers? Which customers are likely to churn?

## Project structure

```
project1-olist/
├── data/                        # raw Olist CSVs (not committed — see Setup)
├── sql/
│   ├── schema.sql                # normalized database schema
│   ├── 01_overview_kpis.sql       # revenue, orders, AOV, monthly/quarterly
│   ├── 02_window_functions.sql     # top customers, top category per state
│   └── 03_cohort_repeat_purchase.sql # cohorts, repeat purchase rate
├── notebooks/
│   └── notebook1.py                # RFM segmentation + churn model
├── build_db.py                      # builds olist.db from the raw CSVs
├── schema_diagram.md                 # entity-relationship diagram
├── insights_summary.md                # 4 key business findings
└── README.md
```

## Setup

1. Download the [Olist dataset from Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
   and place the CSVs in `data/`.
2. Install dependencies:
   ```bash
   pip install pandas scikit-learn
   ```
3. Build the database:
   ```bash
   python3 build_db.py
   ```
   This creates `olist.db` — a single-file SQLite database with all
   tables normalized, indexed, and (importantly) with date columns
   auto-corrected regardless of source formatting.
4. Explore with [DB Browser for SQLite](https://sqlitebrowser.org/) or
   run the queries in `sql/` directly.
5. Run the Python analysis:
   ```bash
   python3 notebooks/notebook1.py
   ```

## What's in here

- **Normalized schema** ([schema_diagram.md](schema_diagram.md)) — 8
  tables linked by primary/foreign keys, including a fix for a real
  data-quality issue (duplicate `review_id` values in the raw reviews
  data).
- **SQL KPIs** (`sql/01_overview_kpis.sql`) — total revenue, orders,
  unique customers, average order value, revenue by region, and
  monthly/quarterly breakdowns.
- **Window functions** (`sql/02_window_functions.sql`) — top customers
  by revenue (`ROW_NUMBER`), top product category per state
  (`PARTITION BY`).
- **Cohort analysis** (`sql/03_cohort_repeat_purchase.sql`) — CTEs
  computing repeat purchase rate and monthly customer acquisition
  cohorts.
- **RFM segmentation** (`notebooks/notebook1.py`) — customers scored
  and grouped into Champions / At Risk / Lost / Regular segments.
- **Churn model** (`notebooks/notebook1.py`) — logistic regression
  predicting churn probability from recency and monetary value
  (ROC AUC ~0.68).

## Key findings

Full write-up in [insights_summary.md](insights_summary.md). Headlines:

- Repeat purchase rate is ~3% — the business is acquisition-driven,
  not retention-driven.
- Revenue is concentrated in São Paulo and Rio de Janeiro.
- ~7% of customers qualify as "Champions" under RFM scoring.
- A simple churn model still finds real signal (ROC AUC 0.68) despite
  extreme class imbalance from the low repeat rate.

## Tech stack

SQLite, SQL (joins, window functions, CTEs), Python (pandas,
scikit-learn), DB Browser for SQLite.
