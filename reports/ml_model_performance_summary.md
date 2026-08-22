# ML Model Performance Summary
### Ecommerce Insights: Delivery & Profitability Optimization

**Prepared by **Ryadul Seam** — Data Analytics & Power BI Consultant, Founder of Seam Analytics**

---

## Overview

Four models were built, spanning both business angles of this project — delivery/logistics and
profitability. Performance is reported honestly throughout, including where a model does not work,
consistent with Seam Analytics' reporting standards.

**Leakage control:** the two delivery models (1 and 2) use only features known **at the moment an
order is placed** — customer segment, category, region, shipping type, order quantity, sales value,
discount, and the *scheduled* shipping days. `days_for_shipment_real` and `shipment_delay` are
intentionally excluded from the feature set, since they are only knowable *after* the shipment has
already happened — including them would leak the answer into the model.

| # | Model | Type | Result | Status |
|---|-------|------|--------|--------|
| 1 | Late Delivery Risk | Classification | ROC-AUC 0.76 | ✅ Production-viable |
| 2 | Shipment Delay Estimate | Regression | R² 0.29 / MAE 1.0 day | ⚠️ Directional only |
| 3 | Order Loss-Risk | Classification | ROC-AUC 0.50 | ❌ No predictive signal (honest finding) |
| 4 | Customer Segmentation | Clustering (RFM + K-Means) | Silhouette 0.38 | ✅ Actionable |

---

## Model 1: Late Delivery Risk Prediction (Classification)

**Target:** `1` if `delivery_status == "Late delivery"`, else `0`. Canceled shipments are excluded.

**Business use:** flag high-risk orders at order-confirmation time so Operations can proactively
expedite shipping or set accurate customer expectations.

| Model | Accuracy | ROC-AUC |
|---|---|---|
| Logistic Regression | 0.692 | 0.749 |
| **Gradient Boosting** | **0.696** | **0.761** |
| Random Forest | 0.659 | 0.730 |

**Best model: Gradient Boosting Classifier** (ROC-AUC 0.761)

```
              precision    recall  f1-score   support
           0       0.60      0.88      0.71      9265
           1       0.86      0.56      0.68     12410
    accuracy                           0.70     21675
```

**Verdict:** a genuine, meaningful lift over a coin flip (0.50) — this model is production-viable
as an early-warning flag, not just a diagnostic exercise. `shipping_type` and
`days_for_shipment_scheduled` drive most of the predictive signal, confirming that carrier/routing
choice at checkout is the single biggest lever Operations has to cut the late-delivery rate.

---

## Model 2: Shipment Delay Estimation (Regression)

**Target:** `shipment_delay` in days (actual shipping days − scheduled shipping days). Positive =
later than promised.

**Business use:** estimate the *number of days* of delay, for a realistic delivery-date range shown
to the customer at checkout.

| Model | R² | MAE (days) |
|---|---|---|
| Linear Regression | 0.281 | 1.00 |
| **Gradient Boosting** | **0.291** | **0.99** |
| Random Forest | 0.159 | 1.05 |

**Verdict:** a moderate, honest result. The model explains roughly a third of delay variance and is
typically off by about a day. This is useful **directionally** (ranking which orders are likely to
run several days late) but should **not** be presented to clients as a precise day-count guarantee.
The remaining ~70% of unexplained variance likely comes from operational factors not captured in
this dataset — warehouse load, carrier-day capacity, weather — which would be the natural next data
request for the client.

---

## Model 3: Order-Level Profitability / Loss-Risk

**Target:** `1` if `profit_per_order < 0` (order lost money), else `0`.

**Business use:** if predictable, this would let Pricing flag risky order configurations (discount
+ category + quantity combinations) before they're confirmed.

| Model | Accuracy | ROC-AUC |
|---|---|---|
| Logistic Regression | 0.813 | 0.497 |
| Gradient Boosting | 0.813 | 0.503 |

**Verdict — honest ML failure, transparently reported:** both classifiers land at **ROC-AUC ≈ 0.50**,
no better than random guessing, despite the high accuracy figure (which is simply the base loss
rate of ~81% "not a loss" and is not a meaningful metric here).

A rules-based breakdown confirms *why* the model fails — loss rate is essentially flat across every
segment of the data:

| Discount Rate Band | Loss Rate |
|---|---|
| 0–10% | 18.4% |
| 10–20% | 18.9% |
| 20–30% | 19.0% |
| 30–50% | 19.3% |
| 50–100% | 23.8% |
| 100%+ | 40.0% (rare edge cases) |

| Category | Loss Rate |
|---|---|
| Furniture | 18.4% |
| Office Supplies | 18.7% |
| Technology | 18.9% |

| Shipping Type | Loss Rate |
|---|---|
| First Class | 18.3% |
| Second Class | 18.4% |
| Standard Class | 18.8% |
| Same Day | 19.4% |

Whether an order loses money is **not explained** by category, segment, region, shipping type, or
discount rate (up to the 50% band). This mirrors a finding from an earlier Seam Analytics project
(Insurance Claims): profitability is almost certainly driven by the **true per-unit cost basis**
(supplier cost, fulfillment cost, return rate) — a field absent from this export.

**Recommendation to the client:** request per-SKU cost data. Without it, order-level loss
prediction is not a solvable modeling problem — only a monitoring one.

---

## Model 4: Customer Segmentation (RFM + K-Means)

**Approach:** Recency / Frequency / Monetary features, standardized and clustered with K-Means.

**Silhouette score by k:**

| k | Silhouette |
|---|---|
| 3 | 0.383 |
| **4** | **0.380** |
| 5 | 0.364 |
| 6 | 0.346 |

k=4 was selected for the best balance of cluster quality and business interpretability.

**Cluster profile (k=4):**

| Cluster | Recency (days) | Frequency | Monetary ($) | % of Customers | Segment Label |
|---|---|---|---|---|---|
| 0 | 112.7 | 4.3 | 976.9 | 26.1% | Champions |
| 1 | 163.5 | 1.8 | 332.6 | 29.4% | Promising New |
| 2 | 403.3 | 3.8 | 738.9 | 18.5% | At-Risk High-Value |
| 3 | 519.0 | 1.3 | 236.6 | 26.0% | Hibernating |

**Verdict:** a silhouette score of ~0.38 is a meaningfully clean separation for real-world customer
behavior data, across four clearly distinct, business-actionable segments:

- **Champions** — recent, frequent, high-spend: protect with loyalty perks, not discounts.
- **Promising New** — recent but low-frequency/low-spend: nurture toward a 2nd/3rd purchase.
- **At-Risk High-Value** — used to spend well but haven't ordered in over a year: the highest-ROI
  target for a win-back campaign.
- **Hibernating** — long-lapsed, low historical value: low-cost automated re-engagement only, not a
  priority for active sales effort.

---

## Summary Table

| Model | Business Angle | Metric | Value | Verdict |
|---|---|---|---|---|
| Late Delivery Risk | Delivery | ROC-AUC | 0.76 | Production-ready |
| Shipment Delay Estimate | Delivery | R² / MAE | 0.29 / 1.0 day | Directional |
| Order Loss-Risk | Profitability | ROC-AUC | 0.50 | No signal — needs cost data |
| Customer Segmentation | Both | Silhouette | 0.38 | Actionable |

All model code, feature definitions, and full outputs are available in
`notebooks/Ecommerce_Insights_Delivery_Optimization.ipynb` and the corresponding standalone scripts
in `/scripts`.

---

## About Seam Analytics


Seam Analytics designs and builds end-to-end BI solutions — from raw data through modeling to a polished, brand-matched dashboard — for teams that need decisions made faster than a manual report cycle allows.

**Ryadul Seam** — Data Analytics & Power BI Consultant, Founder of Seam Analytics

📧 ryadulisla@gmail.com · 

🔗 [linkedin.com/in/ryadulseam-data](https://linkedin.com/in/ryadulseam-data) · 

💻 [github.com/RyadulSeam](https://github.com/RyadulSeam)