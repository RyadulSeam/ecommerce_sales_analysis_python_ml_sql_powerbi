# Executive Summary
### Ecommerce Insights: Delivery & Profitability Optimization — Power BI Dashboard

**Prepared by **Ryadul Seam** — Data Analytics & Power BI Consultant, Founder of Seam Analytics**

---

## Overview

**"Unlocking Insights | Ecommerce Sales & Delivery Report"** is a three-page interactive Power BI
dashboard built on 113,270 US ecommerce orders (April 2021 – December 2022), designed to give
Operations, Sales, and Executive stakeholders a single, drill-down-capable view of sales
performance, delivery reliability, and product/customer profitability — without needing to touch
the underlying notebook or SQL.

The dashboard is organized into three purpose-built pages, navigated through a fixed left-hand
menu:

| Page | Purpose |
|---|---|
| **Summary** | Executive-level KPIs and trend visuals — the default landing view |
| **Details** | City-level performance, product leaderboards, and delivery-status exposure |
| **Grid** | Full order-level transaction table for granular, ad-hoc investigation |

---

## Design & UX Highlights

- **Custom Figma-designed UI**, rebuilt natively in Power BI rather than using default theme
  templates — every card, KPI tile, and chart container follows a consistent rounded-panel layout.
- **Brand-aligned color palette** pulled directly from the client's logo (muted teal/sage green with
  navy and maroon accents), so the dashboard reads as an extension of the client's own brand rather
  than a generic analytics tool.
- **Custom DAX measures** power every KPI card, including year-over-year and month-over-month
  comparisons (MTD vs. MoM) shown alongside each headline metric — not just static totals.
- **Custom tooltips** replace Power BI's default hover behavior, giving stakeholders contextual
  detail (e.g. exact monthly sales figures) without cluttering the base visual.
- **Dynamic "Select Measure" field-parameter** lets a single set of visuals pivot between Total
  Sales, Total Quantity, Total Customers, and Repeat Customers — the chart **and its title** update
  automatically when the measure changes. This was a deliberate design choice to consolidate what
  would otherwise be four separate report pages into one, reducing navigation overhead for
  end users while preserving full analytical depth.
- **Drill-through navigation:** clicking any point on the Monthly Trend chart (Summary page) surfaces
  a contextual tooltip with a direct **"Drill through → GRID"** action, taking the user straight to
  the filtered order-level detail for that month — a guided path from headline trend to raw
  transaction data in a single click.

---

## Key Business Metrics (YTD, Apr 2021 – Dec 2022)

| Metric | YTD | MTD | MoM |
|---|---|---|---|
| Sales | $11.53M (▼ 0.83%) | $745K | ▼ 22.5% |
| Profit | $1.34M (▲ 4.50%) | $87K | ▼ 25.3% |
| Quantity | 107.2K units (▼ 7.29%) | 4,654 | ▼ 33.8% |
| Profit Margin | 11.58% (▲ 5.37%) | 11.7% | ▼ 3.5% |

**Read:** profit margin is improving year-over-year even as raw sales and quantity dip slightly —
a sign the business is selling smarter, not just bigger. The sharper month-over-month declines
across all four metrics reflect the natural order-volume tail-off in the final quarter of the
dataset and are flagged for the client to confirm against their own records.

---

## Delivery Performance (Details Page)

Sales are broken out by delivery outcome, giving a dollar-value view of the delivery problem
identified in the underlying analysis — not just an order count:

- **Late delivery: $6.24M** — the largest single slice of YTD sales exposure
- **Advance shipping: $2.71M**
- **Shipping on time: $2.06M**
- **Shipping canceled:** smallest slice

Over half of all sales dollars are tied to orders that shipped late, reinforcing that delivery
reliability is not a peripheral operational metric — it touches the majority of revenue flowing
through the business.

---

## Product & Category Insights

- **Top 5 products by YTD Sales** are led by Staples-branded office supplies (~$57K, ~$52K, ~$47K
  for the top three), with **Top 5 by YTD Profit** showing a similar but not identical lineup —
  a useful reminder that top-selling and top-profit products aren't always the same SKUs.
- **Bottom 5 products by sales** trail far behind the leaders (as low as $180–$380 in YTD sales),
  useful for flagging discontinuation or bundling candidates.
- **YTD Sales by Category:** Technology leads at **$6.92M (59.98%)**, followed by Office Supplies at
  **$2.52M (21.81%)** and Furniture at **$2.1M (18.21%)** — Technology is the dominant category by a
  wide margin and the natural priority for inventory and fulfillment investment.
- **City Wise Sales Trend** (with YTD, PYTD, and YoY % columns) lets stakeholders spot both growth
  cities (e.g. Albuquerque +45.85% YoY) and declining ones (e.g. Abilene −81.30% YoY) at a glance.

---

## Customer & Regional Insights

- **Customer Segment Performance:** Consumer leads at $6.0M, followed by Corporate at $3.5M and Home
  Office at $2.1M — a clear prioritization order for segment-specific marketing spend.
- **Global Sales Footprint** map shows order density concentrated in the eastern and coastal United
  States, with a long tail of lower-density inland markets — useful for regional logistics planning.
- **Daily Trend for YTD Sales:** Monday is the strongest day ($1.73M) and Friday the weakest
  ($1.51M), a pattern worth testing against staffing and promotional-timing decisions.
- **Monthly Trend for Total Sales:** peaks in October ($2.11M) with a trough in January/February
  (~$1.79M–$1.91M) — a seasonal pattern that can inform inventory and staffing forecasts for the
  next cycle.

---

## Business Value Summary

This dashboard converts the technical findings from the notebook and ML analysis into a
stakeholder-ready decision tool:

1. **Executives** get an at-a-glance health check (Summary page) without needing to interpret raw
   data.
2. **Operations and category managers** get the city-, product-, and delivery-status-level detail
   (Details page) needed to act on the late-delivery and product-performance findings.
3. **Analysts** retain full access to the underlying order-level grid (Grid page) for ad-hoc
   investigation, reachable in one click via drill-through from any monthly trend point.

---

## About Seam Analytics


Seam Analytics designs and builds end-to-end BI solutions — from raw data through modeling to a polished, brand-matched dashboard — for teams that need decisions made faster than a manual report cycle allows.

**Ryadul Seam** — Data Analytics & Power BI Consultant, Founder of Seam Analytics

📧 ryadulisla@gmail.com · 

🔗 [linkedin.com/in/ryadulseam-data](https://linkedin.com/in/ryadulseam-data) · 

💻 [github.com/RyadulSeam](https://github.com/RyadulSeam)