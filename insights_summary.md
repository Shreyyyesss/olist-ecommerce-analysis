# Business Insights — Olist E-Commerce Analysis

## 1. Repeat purchase rate is extremely low (~3%)

Of ~95,000 unique customers, only ~2,900 (3.04%) ever placed a second
order. The overwhelming majority of Olist's revenue comes from
one-time buyers. This single number should reframe how the business
thinks about growth: acquisition, not retention, is currently doing
almost all the work. Any investment in loyalty programs, post-purchase
email flows, or re-engagement campaigns should be evaluated against
this baseline — even a modest lift in repeat rate (say, 3% -> 5%)
would represent a large relative improvement.

## 2. Revenue is heavily concentrated in a few states

Revenue by region shows São Paulo (SP) alone accounts for roughly a
third of total revenue, with Rio de Janeiro (RJ) a distant second.
This concentration makes sense given Brazil's population and economic
distribution, but it also means regional strategy (marketing spend,
seller recruitment, logistics investment) is disproportionately a
São Paulo/Rio story right now. Category preferences also differ by
state (see the top-category-per-state query), suggesting a one-size
regional strategy may be leaving value on the table in smaller states
with different demand patterns.

## 3. RFM segmentation reveals a small but valuable Champions segment

Roughly 7% of customers (Champions: high recency, frequency, and
monetary scores) sit at the top of the value pyramid, while the
majority fall into a "Regular" segment dominated by one-time
purchasers. Because frequency is so heavily skewed toward 1 order per
customer in this dataset, the Frequency dimension of RFM does less
work than Recency and Monetary here — segmentation is really being
driven by *how recently* and *how much* someone spent on their single
order. This is worth stating plainly in any stakeholder-facing summary:
RFM in a low-repeat-rate business behaves differently than in a
subscription or grocery business, and that's a property of Olist's
market, not a modeling flaw.

## 4. Churn is structurally almost universal, and a simple model still finds signal

Framing churn as "never ordered again" makes ~97% of customers
technically churned by definition — a direct consequence of finding
#1. A logistic regression using only recency and monetary value as
features achieved an ROC AUC of ~0.68, meaning the model does capture
real signal distinguishing likely one-time buyers from those with
somewhat higher return-likelihood, even though the class imbalance
makes naive accuracy metrics meaningless here. A production churn
model would need class-imbalance handling (e.g. class weighting or
resampling) and likely more features (product category, delivery
experience, review score) to be genuinely actionable — but even this
simple version confirms that recency and spend carry predictive value.

---

**Overall takeaway**: Olist's business is fundamentally acquisition-driven
rather than retention-driven today. The data doesn't just describe this —
it quantifies exactly how large that imbalance is (97/3 churn split,
3% repeat rate), which is the kind of concrete number a business can
actually set a target against.
