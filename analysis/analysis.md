# Business findings — what the marts say

All figures below come from the models in this project on the bundled
demo dataset (2,000 customers, 8,290 orders, 17,137 sessions,
1,200 subscriptions, Jan 2024 – Dec 2025). Total net revenue:
**€1.27M** on 7,652 completed orders; GMV €1.32M.

## 1. Paid acquisition is underwater; owned channels carry the business

| Channel | CAC | LTV | LTV:CAC | Repeat rate |
|---|---:|---:|---:|---:|
| Organic | €30 | €586 | 19.6 | 90% |
| Email | €62 | €853 | 13.7 | 95% |
| Referral | €88 | €912 | 10.3 | 95% |
| Social | €374 | €359 | **0.96** | 79% |
| Paid search | €644 | €450 | **0.70** | 88% |

Paid search and social return less lifetime revenue than they cost to
acquire (LTV:CAC < 1, before product costs). Every euro moved from paid
search into referral/email mechanics or organic content buys customers
worth 10–20× their acquisition cost. **Recommendation:** cap paid-search
bids to high-intent terms, and fund a referral programme from the savings.

## 2. The funnel leaks most on social traffic

Session-to-purchase conversion: email **16.2%**, referral 13.3%,
paid search 7.7%, organic 7.1%, social **3.2%**. Social also has the
lowest add-to-cart rate (15.6% vs 33.9% for email) — the problem is
intent, not checkout. Landing-page and audience-quality work on social
will beat checkout optimisation for ROI.

## 3. Subscription churn is a plan problem, not a product problem

Average monthly churn in 2025: basic **4.4%**, pro 2.6%, premium **1.4%**.
Premium holds 161 active subscribers but generates €6.4k MRR — nearly as
much as pro's 352 subscribers (€7.0k). Moving basic subscribers up one
tier (annual-plan discount, feature gating) is worth more than acquiring
new basic subscribers at current churn.

## 4. Revenue concentration: Champions and home office

- **Champions** (RFM: recent + frequent) are 380 customers — 22% of buyers —
  but €459k, **36% of net revenue**. At-Risk customers hold another €234k
  of historical revenue; a win-back campaign aimed there protects more
  revenue than broad discounting.
- **Home office** is 59% of net revenue (€749k) at a 37.8% margin, while
  **fitness** earns a 57% margin on only €96k. Bundling fitness/grocery
  add-ons into home-office orders lifts margin without new acquisition.
- Monthly net revenue grew from ~€48k (Jan 2025) to ~€77–83k in H2 2025,
  with AOV stable around €150–177 and refund rate 4–7% — growth is
  volume-driven, not price-driven.

## How to reproduce

```bash
python scripts/generate_data.py
dbt build --profiles-dir .
```

Then query any mart, e.g. `select * from mart_channel_performance;`
in DuckDB. Example queries: `analysis/example_queries.sql`.
