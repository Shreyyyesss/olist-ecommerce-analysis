"""
build_db.py
Creates olist.db (SQLite) from the raw Olist CSVs, using sql/schema.sql
to define the table structure, then loads each CSV's data into its table.

Run this from your project1-olist/ root folder:
    python3 build_db.py
"""
import sqlite3
import pandas as pd
import os

# --- adjust these if your folder names differ ---
DATA_DIR = "data"
SCHEMA_PATH = "sql/schema.sql"
DB_PATH = "olist.db"

# Start fresh each time this script runs
if os.path.exists(DB_PATH):
    os.remove(DB_PATH)

conn = sqlite3.connect(DB_PATH)
cur = conn.cursor()

# 1) Create empty tables from schema.sql
with open(SCHEMA_PATH, "r") as f:
    schema_sql = f.read()
cur.executescript(schema_sql)
print("Tables created from schema.sql\n")

# 2) Map each table to its source CSV
csv_map = {
    "customers": "olist_customers_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "category_translation": "product_category_name_translation.csv",
    "products": "olist_products_dataset.csv",
    "orders": "olist_orders_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "order_payments": "olist_order_payments_dataset.csv",
    "order_reviews": "olist_order_reviews_dataset.csv",
}

# Columns known to contain dates/timestamps, per table.
# If a CSV was ever opened+saved in Excel, dates can get silently
# reformatted (e.g. "2017-10-02 10:56:33" -> "02-10-2017 10:56").
# pandas.to_datetime with dayfirst inference can parse either format
# correctly; we normalize everything back to ISO "YYYY-MM-DD HH:MM:SS"
# before loading into SQLite, so strftime() and date comparisons work
# no matter which format the source file was in.
date_columns = {
    "orders": [
        "order_purchase_timestamp", "order_approved_at",
        "order_delivered_carrier_date", "order_delivered_customer_date",
        "order_estimated_delivery_date",
    ],
    "order_items": ["shipping_limit_date"],
    "order_reviews": ["review_creation_date", "review_answer_timestamp"],
}

def normalize_dates(df, table_name):
    for col in date_columns.get(table_name, []):
        if col not in df.columns:
            continue
        original_nulls = df[col].isna()
        # Pass 1: try ISO / year-first parsing (handles untouched files).
        parsed = pd.to_datetime(df[col], errors="coerce", dayfirst=False)
        # Pass 2: for whatever failed to parse (and wasn't already blank),
        # retry those specific values as day-first -- catches Excel-mangled
        # rows even in a file that's only partially affected.
        still_missing = parsed.isna() & ~original_nulls
        if still_missing.any():
            retry = pd.to_datetime(df.loc[still_missing, col], errors="coerce", dayfirst=True)
            parsed.loc[still_missing] = retry
        df[col] = parsed.dt.strftime("%Y-%m-%d %H:%M:%S")
    return df

# 3) Load each CSV, normalize any date columns, then append into its table
#    (if_exists="append" because the table structure already exists from schema.sql)
for table_name, csv_file in csv_map.items():
    path = os.path.join(DATA_DIR, csv_file)
    df = pd.read_csv(path)
    df = normalize_dates(df, table_name)
    df.to_sql(table_name, conn, if_exists="append", index=False)
    print(f"  Loaded {table_name:<22} <- {csv_file:<40} ({len(df):,} rows)")

# 4) Indexes on columns we'll join/filter on constantly
index_statements = [
    "CREATE INDEX idx_orders_customer_id ON orders(customer_id);",
    "CREATE INDEX idx_items_order_id ON order_items(order_id);",
    "CREATE INDEX idx_items_product_id ON order_items(product_id);",
    "CREATE INDEX idx_payments_order_id ON order_payments(order_id);",
    "CREATE INDEX idx_customers_unique_id ON customers(customer_unique_id);",
]
for stmt in index_statements:
    cur.execute(stmt)
conn.commit()

print(f"\nDone. Database saved as {DB_PATH}")
conn.close()