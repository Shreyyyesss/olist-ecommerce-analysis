import sqlite3
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import classification_report, roc_auc_score

conn = sqlite3.connect("olist.db")

query = """
SELECT
    c.customer_unique_id,
    MAX(o.order_purchase_timestamp) AS last_purchase_date,
    COUNT(DISTINCT o.order_id) AS frequency,
    SUM(oi.price + oi.freight_value) AS monetary
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY c.customer_unique_id
"""

rfm = pd.read_sql(query, conn)
print(rfm.shape)
print(rfm.head())

rfm["last_purchase_date"] = pd.to_datetime(rfm["last_purchase_date"])

# Use the day after the dataset's last order as our "today" reference point
reference_date = rfm["last_purchase_date"].max() + pd.Timedelta(days=1)

rfm["recency"] = (reference_date - rfm["last_purchase_date"]).dt.days

print(rfm[["customer_unique_id", "recency", "frequency", "monetary"]].head())

# Recency: LOWER is better, so we reverse the labels (5 = most recent)
rfm["r_score"] = pd.qcut(rfm["recency"], q=5, labels=[5, 4, 3, 2, 1])

# Frequency: HIGHER is better. Many customers have frequency=1 (most orders
# in this dataset are one-time), so qcut can fail on ties -- use rank first.
rfm["f_score"] = pd.qcut(rfm["frequency"].rank(method="first"), q=5, labels=[1, 2, 3, 4, 5])

# Monetary: HIGHER is better
rfm["m_score"] = pd.qcut(rfm["monetary"], q=5, labels=[1, 2, 3, 4, 5])

rfm[["r_score", "f_score", "m_score"]] = rfm[["r_score", "f_score", "m_score"]].astype(int)

print(rfm.head())

def segment_customer(row):
    r, f, m = row["r_score"], row["f_score"], row["m_score"]
    if r >= 4 and f >= 4 and m >= 4:
        return "Champions"
    elif r <= 2 and f >= 3:
        return "At Risk"
    elif r <= 2 and f <= 2:
        return "Lost"
    else:
        return "Regular"

rfm["segment"] = rfm.apply(segment_customer, axis=1)

print(rfm["segment"].value_counts())

# Churn label: 1 if customer never ordered again (frequency == 1), 0 if they did
rfm["churned"] = (rfm["frequency"] == 1).astype(int)

print(rfm["churned"].value_counts(normalize=True))



# Features: recency and monetary (frequency is what we're predicting, so it can't be a feature)
X = rfm[["recency", "monetary"]]
y = rfm["churned"]

X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)

model = LogisticRegression()
model.fit(X_train, y_train)

y_pred_proba = model.predict_proba(X_test)[:, 1]  # probability of churn
y_pred = model.predict(X_test)

print(classification_report(y_test, y_pred))
print("ROC AUC:", roc_auc_score(y_test, y_pred_proba))

rfm["churn_probability"] = model.predict_proba(rfm[["recency", "monetary"]])[:, 1]

print(rfm[["customer_unique_id", "recency", "monetary", "churn_probability"]].sort_values(
    "churn_probability", ascending=False
).head(10))