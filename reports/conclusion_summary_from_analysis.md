# Conclusion Summary
### Ecommerce Insights: Delivery & Profitability Optimization

**Prepared by **Ryadul Seam** — Data Analytics & Power BI Consultant, Founder of Seam Analytics**

---

## Overview

This project analyzed **113,270 US ecommerce orders** (2021–2022) across Furniture, Office
Supplies, and Technology categories, with two connected objectives:

1. Diagnose why **more than half of all orders arrive late**, and identify the highest-leverage
   fix available to Operations.
2. Diagnose why **nearly 1 in 5 orders lose money**, and determine whether that loss is
   predictable and preventable with the data available.

The analysis moved through a full pipeline — ETL, exploratory analysis, and four machine learning
models — with every finding, including a model that did **not** work, reported honestly.

---

## Key Findings

### Delivery & Logistics

- **54.8% of all orders (62,051 of 113,270) arrive late.** Only 18% ship exactly on schedule. This
  is the single largest operational issue in the dataset — a bigger lever for customer satisfaction
  than any pricing or product change.
- **Shipping type is the strongest driver of both lateness and delay magnitude.** Some carrier
  tiers run consistently later than others across every region and category. A routing/carrier
  review is the highest-leverage, lowest-effort fix available.
- Delay (actual vs. scheduled shipping days) is centered slightly positive — a **systemic tendency
  to run behind schedule**, not a handful of extreme outliers dragging the average.

### Profitability

- **18.7% of orders (21,177 of 113,270) lose money.**
- Critically, this loss rate is **flat at roughly 18–19% across every category, shipping type, and
  discount band up to 50%** — meaning the order attributes available in this dataset do not explain
  which individual orders will be unprofitable. The true driver is almost certainly a **cost-basis
  field not present in this export** (true per-unit or per-SKU cost).
- **Late delivery does not directly erode order-level profit.** Average profit is nearly identical
  for late vs. on-time orders — the real cost of lateness (customer churn, support overhead,
  refunds/chargebacks) lives outside this dataset, which is a separate business case for fixing
  delivery reliability.

### Customer Strategy

- RFM segmentation cleanly separates customers into four actionable groups: **Champions** (~26%),
  **Promising New** (~29%), **At-Risk High-Value** (~19%), and **Hibernating** (~26%).
- The **At-Risk High-Value** segment — customers who used to spend well but haven't ordered in over
  a year — is the clearest, fastest-ROI target for a win-back campaign.
- Revenue concentration follows a classic Pareto pattern: a defined core of top customers drives a
  disproportionate share of total sales, reinforcing where retention effort should focus.

---

## A Note on the Data Quality Review

Before any analysis began, this project surfaced and fixed a **critical hidden bug**: the source
system exports `order_date` and `ship_date` in two interchangeable formats
(`M/D/YYYY` and `D-M-YYYY`), and a naive date parser silently converted **58% of all dates to
missing values** with no error raised. This was fixed with a format-detecting parser, resolving
100% of the dates.

Separately, even after the fix, `ship_date − order_date` was found to correlate with the true
shipment-duration fields (`days_for_shipment_scheduled` / `days_for_shipment_real`) at only
**r = 0.015** — effectively zero. The date columns are unreliable for measuring shipment duration in
this export and were used only for order-volume/seasonality trending, while the scheduled/real
shipment-day fields were treated as the source of truth for all delivery-timing analysis and
modeling.

---

## Recommendations

1. **Prioritize a shipping-carrier/routing review.** This is the single highest-leverage
   intervention identified — it is both the strongest EDA signal and the strongest ML predictor of
   late delivery.
2. **Deploy the Late Delivery Risk model as an at-order-time flag** (see
   `ml_model_performance_summary.md`) so Operations can proactively expedite or notify customers on
   high-risk orders.
3. **Request per-SKU cost data from the client.** Order-level profitability cannot be modeled
   further without it — this is a data-collection gap, not a modeling failure.
4. **Launch a targeted win-back campaign for the "At-Risk High-Value" customer segment.** This is
   the fastest, clearest path to recovering lost revenue from the segmentation analysis.
5. **Treat delivery reliability and profitability as separate initiatives.** The data shows they are
   not directly linked at the order level — fixing one will not automatically fix the other, and
   each deserves its own success metric.


---

## About Seam Analytics

Seam Analytics designs and builds end-to-end BI solutions — from raw data through modeling to a polished, brand-matched dashboard — for teams that need decisions made faster than a manual report cycle allows.

**Ryadul Seam** — Data Analytics & Power BI Consultant, Founder of Seam Analytics

📧 ryadulisla@gmail.com · 

🔗 [linkedin.com/in/ryadulseam-data](https://linkedin.com/in/ryadulseam-data) · 

💻 [github.com/RyadulSeam](https://github.com/RyadulSeam)
