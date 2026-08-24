# 📦 Ecommerce Insights: Delivery & Profitability Optimization

**End-to-End Delivery Reliability & Profitability Diagnostic for US Ecommerce Operations**

![Dashboard Summary](dashboard_images/summary_analysis.png)

Analyzing **113,270 US ecommerce orders (Apr 2021 – Dec 2022)** across Furniture, Office Supplies, and Technology to diagnose why more than half of all orders arrive late and nearly 1 in 5 lose money — using **Python, PostgreSQL, Machine Learning, and Power BI**.

---

## 📌 Table of Contents

- [Project Overview](#-project-overview)
- [Business Problem](#-business-problem)
- [Dataset](#-dataset)
- [Tech Stack](#-tech-stack)
- [Project Structure](#-project-structure)
- [Pipeline Workflow](#-pipeline-workflow)
- [Data Cleaning & Feature Engineering](#-data-cleaning--feature-engineering)
- [SQL Analysis Highlights](#-sql-analysis-highlights)
- [Power BI Dashboard](#-power-bi-dashboard)
- [Key Insights](#-key-insights)
- [Machine Learning Models](#-machine-learning-models)
- [Getting Started](#-getting-started)
- [Reports](#-reports)
- [Limitations](#-limitations)
- [Final Recommendations](#-final-recommendations)
- [Author & Contact](#-author--contact)
- [License](#-license)

---

## 📌 Project Overview

This project analyzes **113,270 US ecommerce orders** placed between April 2021 and December 2022, covering three product categories (Furniture, Office Supplies, Technology), customer segments (Consumer, Corporate, Home Office), and full order-to-delivery lifecycle fields. It simulates a real-world consulting engagement for Operations, Pricing, and Customer Retention teams who need to move past a healthy-looking top-line number and understand *why* orders are late, *why* some orders lose money, and *which customers* are worth fighting to keep.

Before any analysis began, the project surfaced and fixed a **critical hidden data-quality bug**: a naive date parser was silently converting **58% of all `order_date` / `ship_date` values to missing** because the source system exports dates in two interchangeable formats (`M/D/YYYY` and `D-M-YYYY`). A format-detecting parser resolved 100% of the dates — but a second check then revealed that even the corrected date columns barely correlate with the *true* shipment-duration fields (`r = 0.015`), so all delivery-timing analysis and modeling was redirected to the scheduled/real shipment-day fields as the source of truth.

The project follows a complete analytics lifecycle — ETL, exploratory analysis, four machine learning models, and a polished, Figma-designed Power BI dashboard — delivered alongside a stakeholder-facing presentation deck and a full SQL business-action guide.

**Key result:** **54.8% of all orders (62,051 of 113,270) arrive late**, and **18.7% (21,177)** lose money — but these two problems are *not* the same problem. A leakage-controlled Gradient Boosting model flags late-delivery risk at order time with **ROC-AUC 0.76**, while an honestly-reported profitability model returns **ROC-AUC ~0.50** (no signal), pointing squarely at a missing per-SKU cost field rather than a modeling failure.

📄 Full narrative available in `reports/executive_summary_from_power_bi_dashboard.md` and `reports/conclusion_summary_from_analysis.md`

---

## 💼 Business Problem

On paper, this is an $11.5M-a-year ecommerce operation with a healthy, improving profit margin. But two structural problems sit underneath that headline number, unaddressed:

1. **Delivery reliability is broken at scale** — is lateness driven by a few bad regions or categories, or is it systemic? And can it be predicted *before* an order ships, so Operations can intervene?
2. **A meaningful share of orders lose money** — is that loss explained by discounting, category, or shipping choices (and therefore fixable with a pricing rule), or does it require data the business doesn't currently have?
3. **Which customers are worth actively fighting to keep** — and does the answer change if delivery and profitability are considered together?

---

## 🗃️ Dataset

- **Source:** US ecommerce transaction export (order, product, customer, and delivery-level fields)
- **Scope:** 113,270 orders, April 2021 – December 2022
- **Key Columns:** order/ship dates (mixed format), customer segment/city/state/region, category & product name, order quantity, sales & profit per order, discount, delivery status, shipping type, scheduled vs. real shipment days
- **Processed Versions:** Cleaned, type-cast, and feature-engineered dataset stored in `data/cleaned_data/ecommerce_cleaned.csv`, with a companion `data/cleaned_data/states_cleaned.csv` for lat/long mapping

---

## 🛠️ Tech Stack

| Layer | Tools |
|---|---|
| Database | PostgreSQL |
| ETL & Analysis | Python (pandas, numpy) |
| Machine Learning | scikit-learn (Logistic Regression, Gradient Boosting, Random Forest, KMeans) |
| Visualization (EDA) | matplotlib, seaborn |
| BI Dashboard | Power BI (Power Query, DAX, field parameters, drill-through) |
| Dashboard Design | Figma (custom UI designed before rebuilding natively in Power BI) |
| Data Modeling | Relational schema with custom DAX measures |
| Others | Git, GitHub, python-dotenv, SQLAlchemy, psycopg2 |

---

## 🗂️ Project Structure

```bash
ecommerce_sales_analysis_python_ml_sql_powerbi/
│   .gitignore
│   LICENSE
│   README.md
│
├───dashboard_images                                        # Power BI page exports
│       details_analysis.png
│       grid.png
│       summary_analysis.png
│       summary_with_drill_through.png
│
├───dashboard_video                                         # Full dashboard walkthrough
│       Ecommerce_Insights_Delivery_Optimization.mp4
│
├───data
│   ├───cleaned_data                                         # Cleaned, feature-engineered CSVs
│   │       ecommerce_cleaned.csv
│   │       states_cleaned.csv
│   │
│   └───raw_data                                             # Original source CSVs
│           ecommerce_data.csv
│           us_state_long_lat_codes.csv
│
├───dax
│       measures.dax                                         # Power BI DAX measures
│
├───notebooks
│   │   Ecommerce_Insights_Delivery_Optimization_Analysis.ipynb
│   │
│   └───eda_images                                            # 16 EDA charts (distributions, correlations, Pareto, trends)
│
├───reports
│       conclusion_summary_from_analysis.md
│       executive_summary_from_power_bi_dashboard.md
│       ml_model_performance_summary.md
│       project_presentation.pdf
│
├───scripts                                                   # Sequential ETL → EDA → ML pipeline
│       01_etl_pipeline.py
│       02_eda_visualizations.py
│       03_late_delivery_risk_model.py
│       04_shipment_delay_model.py
│       05_profitability_loss_risk_model.py
│       06_customer_segmentation_model.py
│       07_postgresql_upload.py
│
└───sql
        ecommerce_queries.sql
        how_to_use_these_queries_to_grow_your_business.md
```

---

## 🔄 Pipeline Workflow

```
Raw CSV (113,270 ecommerce orders)
        │
        ▼
  01_etl_pipeline.py            → format-detecting date parser, missing-value handling,
                                   type conversion, feature engineering
        │
        ▼
  02_eda_visualizations.py      → 16 exploratory charts: distributions, delivery status,
                                   shipping-type delay, correlation matrix, Pareto, monthly trend
        │
        ├──▶ 03_late_delivery_risk_model.py     (Classification: Logistic / GB / RF)
        ├──▶ 04_shipment_delay_model.py         (Regression: Linear / GB / RF)
        ├──▶ 05_profitability_loss_risk_model.py (Classification + rules-based breakdown)
        └──▶ 06_customer_segmentation_model.py  (RFM + K-Means, k=4)
        │
        ▼
  07_postgresql_upload.py       → loads raw data into PostgreSQL
        │
        ▼
  PostgreSQL                    → sql/ecommerce_queries.sql (KPIs, RFM, cohort, CLV, Pareto, geo-opportunity)
        │
        ▼
  Power BI                      → dax/measures.dax + 3-page dashboard → Executive Summary & Presentation
```

---

## 🧹 Data Cleaning & Feature Engineering

- Standardized column names (lowercase, underscores, stripped punctuation)
- **Fixed a silent 58%-null bug:** built a format-detecting date parser to resolve `order_date` / `ship_date` values exported in two interchangeable formats (`M/D/YYYY` vs. `D-M-YYYY`), then confirmed via correlation check (`r = 0.015`) that even the corrected date fields are unreliable for measuring shipment duration — `days_for_shipment_scheduled` / `days_for_shipment_real` were used as the source of truth for all delivery-timing work instead
- Imputed missing categorical fields as `"Unknown"` and missing numeric fields as `0` rather than dropping records
- Engineered `shipment_delay` (real − scheduled shipping days), `profit_margin`, a binary `late_delivery_flag`, `order_month` for seasonality trending, and `discount_rate` (discount as a % of sale value) for the profitability model
- **Leakage control:** the two delivery models deliberately exclude `days_for_shipment_real` and `shipment_delay` from their feature sets, since both are only knowable *after* a shipment has happened

---

## 📊 SQL Analysis Highlights

The `sql/ecommerce_queries.sql` file contains 40+ modular, CTE- and window-function-driven queries, with every query mapped to a specific growth action in the companion `sql/how_to_use_these_queries_to_grow_your_business.md` guide. Coverage includes:

- Core overview KPIs (YTD/MTD Sales, Profit, Quantity, Profit Margin)
- City-, state-, and region-wise sales trend with YoY % and trend arrows
- Top/Bottom 5 products by YTD Sales and YTD Profit
- **RFM Analysis** (Recency, Frequency, Monetary) for customer segmentation
- **Customer Cohort Analysis** (retention by first-purchase month) and **CLV approximation**
- **Product Profitability Matrix** (Stars / Cash Cows / Dogs / Question Marks)
- Late Delivery Impact on Profit and on Customer Repeat Rate
- Shipping Type Efficiency and Shipping Cost Efficiency vs. Profit Leakage
- Price Sensitivity / Discount Elasticity by Segment
- Geographic Opportunity Score (under-penetrated, high-potential states)
- Next Best Action — customers ready for upsell/cross-sell

---

## 📈 Power BI Dashboard

**"Unlocking Insights | Ecommerce Sales & Delivery Report"** — a three-page interactive Power BI dashboard, navigated through a fixed left-hand menu, with a custom Figma-designed UI (teal/sage green with navy and maroon accents) rebuilt natively in Power BI:

- **Summary** — YTD/MTD/MoM KPI cards (Sales, Profit, Quantity, Profit Margin), City Wise Sales Trend table, Top/Bottom 5 Products by Sales and Profit, and YTD Sales by Delivery Status
- **Details** — Daily and Monthly sales trend, Global Sales Footprint map, Customer Segment Performance, and YTD Sales by Category — with a **drill-through** from any point on the Monthly Trend chart straight into the order-level Grid
- **Grid** — Full order-level transaction table for granular, ad-hoc investigation

| Summary | Details |
|---|---|
| ![Summary](dashboard_images/summary_analysis.png) | ![Details](dashboard_images/details_analysis.png) |

| Drill-Through | Grid |
|---|---|
| ![Drill-through](dashboard_images/summary_with_drill_through.png) | ![Grid](dashboard_images/grid.png) |

**Design highlights:**
- Dynamic **"Select Measure" field parameter** pivots a single set of visuals between Total Sales, Total Quantity, Total Customers, and Repeat Customers — chart *and* title update automatically
- Custom DAX-driven KPI cards with YTD, MTD, PYTD, PMTD, YOY, and MoM variants for every headline metric (`dax/measures.dax`)
- Custom tooltips replace Power BI's default hover behavior
- One-click **drill-through** from the Monthly Trend chart to the raw Grid page

📽️ Full dashboard walkthrough: `dashboard_video/Ecommerce_Insights_Delivery_Optimization.mp4`
📽️ Full presentation deck: `reports/project_presentation.pdf`

---

## 🔍 Key Insights

- **54.8% of all orders (62,051 of 113,270) arrive late** — the single largest operational finding in the dataset. Only 18% ship exactly on schedule.
- **Shipping type is the strongest driver of both lateness and delay magnitude** — some carrier tiers run consistently later than others across every region and category, making a carrier/routing review the highest-leverage, lowest-effort fix available.
- **18.7% of orders (21,177) lose money** — but this loss rate is **flat at ~18–19% across every category, shipping type, and discount band up to 50%**, meaning the order attributes in this dataset don't explain which individual orders will be unprofitable. The likely driver is a per-SKU cost field absent from the export.
- **Late delivery does not directly erode order-level profit** — average profit is nearly identical for late vs. on-time orders. The real cost of lateness (churn, support overhead, refunds) lives outside this dataset.
- **Technology dominates revenue** at $6.92M (59.98% of YTD sales), well ahead of Office Supplies ($2.52M, 21.81%) and Furniture ($2.1M, 18.21%).
- **RFM segmentation** cleanly separates customers into four actionable groups, with the **At-Risk High-Value** segment (~18.5%, avg. $739 historical spend, 403 days since last order) standing out as the fastest-ROI win-back target.

Full strategic narrative available in `reports/conclusion_summary_from_analysis.md`.

---

## 🤖 Machine Learning Models

Four models were built, spanning both business angles of this project — delivery/logistics and profitability — with performance reported honestly throughout, **including where a model does not work**.

| # | Model | Type | Result | Verdict |
|---|---|---|---|---|
| 1 | Late Delivery Risk | Classification (Gradient Boosting) | ROC-AUC 0.761 / Accuracy 0.696 | ✅ Production-viable |
| 2 | Shipment Delay Estimate | Regression (Gradient Boosting) | R² 0.291 / MAE 0.99 days | ⚠️ Directional only |
| 3 | Order Loss-Risk | Classification (Logistic / GB) | ROC-AUC ~0.50 | ❌ No predictive signal (honest finding) |
| 4 | Customer Segmentation | RFM + K-Means (k=4) | Silhouette 0.380 | ✅ Actionable |

- **Model 1 (Late Delivery Risk):** leakage-controlled — uses only features known *at order time* (segment, category, region, shipping type, quantity, sales, discount, scheduled shipping days). `shipping_type` and `days_for_shipment_scheduled` drive most of the predictive signal.
- **Model 2 (Shipment Delay):** explains roughly a third of delay variance and is typically off by about a day — useful for *ranking* risk, not for a precise day-count promise to customers.
- **Model 3 (Order Loss-Risk):** an honest ML failure. Both classifiers land at ROC-AUC ≈ 0.50 despite ~81% accuracy (a base-rate artifact, not a meaningful score). A rules-based breakdown confirms loss rate is essentially flat across every segment — the true driver is almost certainly a cost-basis field not present in this export.
- **Model 4 (Customer Segmentation):** four business-actionable clusters — **Champions** (26.1%), **Promising New** (29.4%), **At-Risk High-Value** (18.5%), **Hibernating** (26.0%) — selected at k=4 for the best balance of cluster quality and interpretability.

Scripts: `scripts/03_late_delivery_risk_model.py` · `04_shipment_delay_model.py` · `05_profitability_loss_risk_model.py` · `06_customer_segmentation_model.py`

Full metric breakdown, confusion matrices, and feature-importance discussion in `reports/ml_model_performance_summary.md`.

---

## ⚙️ Getting Started

### Prerequisites

**Required:**
- Python 3.11+ ![Python](https://img.shields.io/badge/Python-3.11+-blue)
- PostgreSQL (local or hosted) ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-13+-blue)
- Power BI Desktop (to open/edit the dashboard) ![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-yellow)

**Recommended Tools:**
- VS Code (with Python extension)
- Jupyter Notebook (for exploratory analysis)
- Git & GitHub

### Install Dependencies

```bash
git clone https://github.com/RyadulSeam/ecommerce_sales_analysis_python_ml_sql_powerbi.git
cd ecommerce_sales_analysis_python_ml_sql_powerbi
pip install -r requirements.txt
```

### Configure the Database

Create a `.env` file in the project root with your PostgreSQL credentials:

```
DB_USERNAME=your_username
DB_PASSWORD=your_password
DB_HOST=localhost
DB_PORT=5432
DB_NAME=your_database
```

### Run the Pipeline

```bash
cd scripts
python 01_etl_pipeline.py
python 02_eda_visualizations.py
python 03_late_delivery_risk_model.py
python 04_shipment_delay_model.py
python 05_profitability_loss_risk_model.py
python 06_customer_segmentation_model.py
python 07_postgresql_upload.py
```

> **Note:** Then run `sql/ecommerce_queries.sql` against the loaded PostgreSQL tables to reproduce the KPIs, RFM segments, and growth-opportunity scores feeding the dashboard, and open the Power BI file to explore the dashboard interactively.

### View the Dashboard

Explore the static page exports in `dashboard_images/`, watch the full walkthrough in `dashboard_video/`, or open the SQL queries and DAX measures directly to see the logic behind the dashboard.

The `.pbix` file itself isn't shared publicly, to prevent unauthorized reuse (a live file can too easily be re-uploaded under someone else's name). If you're a Retail or Logistics team looking for a similar dashboard, ETL pipeline, or predictive model built on **your own** operational data, reach out via [LinkedIn](https://www.linkedin.com/in/ryadulseam-data) or email — I build these end-to-end.

---

## 📁 Reports

- 📄 **[Executive Summary](reports/executive_summary_from_power_bi_dashboard.md)** — dashboard-facing overview for Operations, Sales, and Executive stakeholders
- 🗒️ **[Conclusion Summary](reports/conclusion_summary_from_analysis.md)** — full analytical narrative and recommendations
- 🤖 **[ML Model Performance Summary](reports/ml_model_performance_summary.md)** — detailed metrics, honest failure analysis, and business use for all four models
- 📊 **[Project Presentation](reports/project_presentation.pdf)** — stakeholder-facing slide deck ("Uncovering the Hidden Revenue Leaks in E-Commerce: An End-to-End Diagnostic of 113,270 Orders")
- 📘 **[How to Use These Queries to Grow Your Business](sql/how_to_use_these_queries_to_grow_your_business.md)** — maps every SQL query to a specific growth action

---

## ⚠️ Limitations

- Order-level profitability could not be modeled further without per-SKU cost data — this is a data-collection gap, not a modeling failure, and is the clearest next step for the client.
- The Shipment Delay regression explains only ~29% of variance; the remaining variance likely stems from operational factors not captured in this export (warehouse load, carrier-day capacity, weather).
- The native `order_date` / `ship_date` fields remain unreliable for measuring shipment duration even after the format fix (`r = 0.015` vs. the true shipment-duration fields) and were used only for order-volume/seasonality trending, not delivery-timing analysis.
- Sharper month-over-month declines in the final quarter of the dataset reflect a natural order-volume tail-off and are flagged for the client to confirm against their own records.
- All ML models are exploratory/demonstrative and have not been validated on out-of-sample or out-of-time data — a required next step before any production use.

---

## ✅ Final Recommendations

- Prioritize a **shipping-carrier/routing review** — the single highest-leverage intervention identified, and both the strongest EDA signal and the strongest ML predictor of late delivery
- Deploy the **Late Delivery Risk model as an at-order-time flag** so Operations can proactively expedite or notify customers on high-risk orders
- **Request per-SKU cost data from the client** — order-level profitability cannot be modeled further without it
- Launch a **targeted win-back campaign for the "At-Risk High-Value" customer segment** — the fastest, clearest path to recovering lost revenue
- **Treat delivery reliability and profitability as separate initiatives** — the data shows they are not directly linked at the order level, and each deserves its own success metric

---

## 👤 Author & Contact

**Ryadul Seam**

**Data Analytics & Power BI Consultant | Founder @ SEAM ANALYTICS**

I help Retail, Logistics, and Ecommerce teams turn raw operational data into clear, actionable business insights — from ETL pipelines and honest ML diagnostics to interactive Power BI dashboards like this one, built on your own operational data.

- 📧 Email: [ryadulisla@gmail.com](mailto:ryadulisla@gmail.com)
- 🔗 LinkedIn: [linkedin.com/in/ryadulseam-data](https://www.linkedin.com/in/ryadulseam-data)
- 💻 GitHub: [github.com/RyadulSeam](https://github.com/RyadulSeam)

Feel free to connect or reach out to collaborate on your next analytics project.

---

## 📄 License ![License](https://img.shields.io/badge/License-MIT-green)

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

<p align="center">Built with 📦 for data-driven ecommerce delivery & profitability decisions<br>⭐ Star this repo if you found it useful!</p>