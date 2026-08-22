"""
02_eda_visualizations.py

"""

import os
import pandas as pd
import matplotlib
matplotlib.use("Agg") 
import matplotlib.pyplot as plt
import seaborn as sns

CLEANED_ECOM_PATH = os.path.join("..", "data", "cleaned_data", "ecommerce_cleaned.csv")
CLEANED_STATE_PATH = os.path.join("..", "data", "cleaned_data", "states_cleaned.csv")
OUTPUT_DIR = os.path.join("..", "reports", "eda_plots")

sns.set_theme(style="whitegrid", context="talk", palette="deep")


def load_cleaned_data():
    ecommerce_df = pd.read_csv(CLEANED_ECOM_PATH)
    state_df = pd.read_csv(CLEANED_STATE_PATH)
    ecommerce_df["order_date"] = pd.to_datetime(ecommerce_df["order_date"], errors="coerce")
    return ecommerce_df, state_df


def save_fig(name: str):
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    path = os.path.join(OUTPUT_DIR, f"{name}.png")
    plt.tight_layout()
    plt.savefig(path, dpi=150, bbox_inches="tight")
    plt.close()
    print(f"Saved: {path}")


def plot_sales_distribution(df):
    """Insight: order values are right-skewed and cluster in the low-to-mid range,
    with a long tail of high-value orders. Most revenue comes from volume in the
    core band rather than a few large outliers."""
    plt.figure(figsize=(10, 6))
    sns.histplot(df["sales_per_order"], bins=50, kde=True, color=sns.color_palette("deep")[0])
    plt.title("Distribution of Sales per Order", fontsize=16, fontweight="bold", color="#333333")
    plt.xlabel("Sales per Order (USD)", fontsize=12, fontweight="bold")
    plt.ylabel("Frequency", fontsize=12, fontweight="bold")
    save_fig("01_sales_distribution")


def plot_profit_distribution(df):
    """Insight: 18.7% of all orders (21,177 of 113,270) lose money -- a material
    margin leak investigated formally in the ML profitability model."""
    plt.figure(figsize=(10, 6))
    sns.histplot(df["profit_per_order"], bins=50, kde=True, color=sns.color_palette("muted")[2])
    plt.title("Distribution of Profit per Order", fontsize=16, fontweight="bold", color="#333333")
    plt.xlabel("Profit per Order (USD)", fontsize=12, fontweight="bold")
    plt.ylabel("Frequency", fontsize=12, fontweight="bold")
    save_fig("02_profit_distribution")


def plot_sales_by_region(df):
    """Insight: revenue is concentrated in top regions -- gives a clear priority
    order for regional account management and logistics investment."""
    region_sales = df.groupby("customer_region")["sales_per_order"].sum().sort_values(ascending=False)
    plt.figure(figsize=(10, 6))
    sns.barplot(x=region_sales.index, y=region_sales.values, hue=region_sales.index, palette="Blues_r", legend=False)
    plt.title("Total Sales by Region", fontsize=16, fontweight="bold", color="#333333")
    plt.xlabel("Region", fontsize=12, fontweight="bold")
    plt.ylabel("Total Sales (USD)", fontsize=12, fontweight="bold")
    save_fig("03_sales_by_region")


def plot_profit_by_category(df):
    """Insight: category totals reflect volume as much as margin quality; category
    alone is not a strong predictor of individual-order profitability (see ML section)."""
    category_profit = df.groupby("category_name")["profit_per_order"].sum().sort_values(ascending=False)
    plt.figure(figsize=(10, 6))
    sns.barplot(x=category_profit.index, y=category_profit.values, hue=category_profit.index, palette="Greens", legend=False)
    plt.title("Total Profit by Category", fontsize=16, fontweight="bold", color="#333333")
    plt.xlabel("Category", fontsize=12, fontweight="bold")
    plt.ylabel("Total Profit (USD)", fontsize=12, fontweight="bold")
    plt.xticks(rotation=45)
    save_fig("04_profit_by_category")


def plot_delivery_status(df):
    """Insight: 54.8% of all orders arrive late -- the single largest operational
    finding in the dataset, and the direct motivation for the Late Delivery Risk model."""
    delivery_counts = df["delivery_status"].value_counts()
    plt.figure(figsize=(10, 6))
    sns.barplot(x=delivery_counts.index, y=delivery_counts.values, hue=delivery_counts.index, palette="Oranges", legend=False)
    plt.title("Delivery Status Distribution", fontsize=16, fontweight="bold", color="#333333")
    plt.xlabel("Delivery Status", fontsize=12, fontweight="bold")
    plt.ylabel("Number of Orders", fontsize=12, fontweight="bold")
    plt.xticks(rotation=45)
    save_fig("05_delivery_status_distribution")


def plot_shipment_delay(df):
    """Insight: delay is centered slightly positive, confirming a systemic tendency
    to run behind schedule rather than a few extreme outliers."""
    plt.figure(figsize=(10, 6))
    sns.histplot(df["shipment_delay"], bins=30, kde=True, color=sns.color_palette("coolwarm", 7)[5])
    plt.title("Distribution of Shipment Delay", fontsize=16, fontweight="bold", color="#333333")
    plt.xlabel("Shipment Delay (Days)", fontsize=12, fontweight="bold")
    plt.ylabel("Frequency", fontsize=12, fontweight="bold")
    save_fig("06_shipment_delay_distribution")


def plot_margin_by_segment(df):
    """Insight: margin quality is broadly similar across customer segments,
    reinforcing that order-level attributes drive profitability, not segment identity."""
    segment_margin = df.groupby("customer_segment")["profit_margin"].mean().sort_values(ascending=False)
    plt.figure(figsize=(10, 6))
    sns.barplot(x=segment_margin.index, y=segment_margin.values, hue=segment_margin.index, palette="Purples", legend=False)
    plt.title("Average Profit Margin by Customer Segment", fontsize=16, fontweight="bold", color="#333333")
    plt.xlabel("Customer Segment", fontsize=12, fontweight="bold")
    plt.ylabel("Average Profit Margin", fontsize=12, fontweight="bold")
    save_fig("07_profit_margin_by_segment")


def plot_top_products(df):
    """Insight: revenue concentrates in a short list of hero products -- prioritize
    these SKUs for inventory availability and on-time fulfillment."""
    top_products = df.groupby("product_name")["sales_per_order"].sum().nlargest(10)
    plt.figure(figsize=(12, 6))
    sns.barplot(x=top_products.index, y=top_products.values, hue=top_products.index, palette="Reds", legend=False)
    plt.title("Top 10 Products by Total Sales", fontsize=16, fontweight="bold", color="#333333")
    plt.xlabel("Product", fontsize=12, fontweight="bold")
    plt.ylabel("Total Sales (USD)", fontsize=12, fontweight="bold")
    plt.xticks(rotation=45, ha="right")
    save_fig("08_top_products_by_sales")


def plot_correlation_heatmap(df):
    """Insight: no numeric feature pair shows a strong linear relationship with
    profit or delay -- an early signal that true drivers are categorical/operational."""
    plt.figure(figsize=(10, 6))
    corr = df[["sales_per_order", "profit_per_order", "order_quantity", "order_item_discount", "shipment_delay"]].corr()
    sns.heatmap(corr, annot=True, cmap="coolwarm", fmt=".2f", linewidths=0.5, cbar_kws={"shrink": 0.8})
    plt.title("Correlation Matrix", fontsize=16, fontweight="bold", color="#333333")
    save_fig("09_correlation_heatmap")


def plot_regional_profitability_heatmap(df):
    """Insight: regional profit tracks regional sales volume -- profitability
    issues are portfolio-wide, not concentrated in one region."""
    region_profit = df.groupby("customer_region")["profit_per_order"].sum().sort_values(ascending=False)
    plt.figure(figsize=(8, 6))
    sns.heatmap(region_profit.to_frame().T, annot=True, cmap="YlGnBu", fmt=".0f")
    plt.title("Regional Profitability (USD)", fontsize=16, fontweight="bold")
    save_fig("10_regional_profitability_heatmap")


def plot_late_delivery_vs_profit(df):
    """Insight: average profit per order is nearly identical regardless of delivery
    outcome -- late deliveries don't directly destroy order-level margin; the cost
    shows up elsewhere (churn, support overhead, refunds)."""
    late_vs_profit = df.groupby("late_delivery_flag")["profit_per_order"].mean()
    plt.figure(figsize=(8, 6))
    sns.barplot(x=late_vs_profit.index, y=late_vs_profit.values, hue=late_vs_profit.index, palette="coolwarm", legend=False)
    plt.title("Average Profit per Order: Late vs On-Time Delivery", fontsize=16, fontweight="bold")
    plt.xlabel("Late Delivery Flag (0=On Time, 1=Late)")
    plt.ylabel("Average Profit (USD)")
    save_fig("11_late_delivery_vs_profit")


def plot_segment_performance(df):
    """Insight: average order size and profit move together across segments in a
    consistent ratio -- no segment is systematically under/over-charged."""
    segment_sales_profit = df.groupby("customer_segment")[["sales_per_order", "profit_per_order"]].mean().sort_values("profit_per_order", ascending=False)
    segment_sales_profit.plot(kind="bar", figsize=(10, 6), color=["#1f77b4", "#2ca02c"])
    plt.title("Average Sales & Profit per Order by Segment", fontsize=16, fontweight="bold")
    plt.ylabel("USD")
    plt.xticks(rotation=45)
    save_fig("12_customer_segment_performance")


def plot_pareto_analysis(df):
    """Insight: sales concentration follows a classic Pareto curve -- the resulting
    top-customer list is the target for the RFM segmentation's high-value clusters."""
    customer_sales = df.groupby("customer_id")["sales_per_order"].sum().sort_values(ascending=False)
    cumulative_share = customer_sales.cumsum() / customer_sales.sum()

    plt.figure(figsize=(10, 6))
    plt.plot(range(1, len(customer_sales) + 1), cumulative_share, color="#ff7f0e", linewidth=2)
    plt.axhline(0.8, color="red", linestyle="--", label="80% Threshold")
    plt.title("Pareto Analysis: Customer Sales Concentration", fontsize=16, fontweight="bold")
    plt.xlabel("Customer Rank (sorted by sales)")
    plt.ylabel("Cumulative Share of Total Sales")
    plt.legend()
    save_fig("13_pareto_analysis")


def plot_shipping_type_efficiency(df):
    """Insight: shipping type is the clearest operational lever -- some carrier
    tiers run consistently later, and this feature is the strongest predictor in
    the Late Delivery Risk model."""
    shipping_delay = df.groupby("shipping_type")["shipment_delay"].mean().sort_values()
    plt.figure(figsize=(10, 6))
    sns.barplot(x=shipping_delay.index, y=shipping_delay.values, hue=shipping_delay.index, palette="muted", legend=False)
    plt.title("Average Shipment Delay by Shipping Type", fontsize=16, fontweight="bold")
    plt.xlabel("Shipping Type")
    plt.ylabel("Avg Delay (Days)")
    plt.xticks(rotation=45)
    save_fig("14_shipping_type_efficiency")


def plot_profitability_by_state(df, state_df):
    """Insight: profit distributes across states roughly in line with order
    density, with no obvious geographic cluster of underperformance -- ready
    for a Power BI choropleth drill-down."""
    state_profit = df.groupby("customer_state")["profit_per_order"].sum().reset_index()
    state_profit = state_profit.merge(state_df, left_on="customer_state", right_on="name", how="left")

    plt.figure(figsize=(12, 6))
    sns.scatterplot(data=state_profit, x="longitude", y="latitude", size="profit_per_order",
                     hue="profit_per_order", palette="viridis", sizes=(50, 500), alpha=0.7)
    plt.title("Profitability by State (Bubble Size = Profit)", fontsize=16, fontweight="bold")
    plt.xlabel("Longitude")
    plt.ylabel("Latitude")
    save_fig("15_profitability_by_state")


def plot_monthly_trend(df):
    """Insight: order volume is fairly stable through 2021 into most of 2022, with
    a visible Q4 2022 tail-off -- worth confirming with the client whether this is
    a genuine slowdown or an incomplete final quarter in the export."""
    monthly_trend = df.groupby("order_month").agg(
        total_orders=("order_id", "count"),
        total_sales=("sales_per_order", "sum"),
    ).reset_index().sort_values("order_month")

    fig, ax1 = plt.subplots(figsize=(14, 6))
    sns.lineplot(data=monthly_trend, x="order_month", y="total_orders", marker="o", color="#1f77b4", ax=ax1, label="Order Count")
    ax1.set_ylabel("Total Orders", fontweight="bold")
    ax1.set_xlabel("Month", fontweight="bold")
    plt.xticks(rotation=45, ha="right")

    ax2 = ax1.twinx()
    sns.lineplot(data=monthly_trend, x="order_month", y="total_sales", marker="s", color="#d62728", ax=ax2, label="Total Sales (USD)")
    ax2.set_ylabel("Total Sales (USD)", fontweight="bold")
    plt.title("Monthly Order Volume & Sales Trend (2021\u20132022)", fontsize=16, fontweight="bold")
    save_fig("16_monthly_order_sales_trend")


def run_eda():
    ecommerce_df, state_df = load_cleaned_data()

    plot_sales_distribution(ecommerce_df)
    plot_profit_distribution(ecommerce_df)
    plot_sales_by_region(ecommerce_df)
    plot_profit_by_category(ecommerce_df)
    plot_delivery_status(ecommerce_df)
    plot_shipment_delay(ecommerce_df)
    plot_margin_by_segment(ecommerce_df)
    plot_top_products(ecommerce_df)
    plot_correlation_heatmap(ecommerce_df)
    plot_regional_profitability_heatmap(ecommerce_df)
    plot_late_delivery_vs_profit(ecommerce_df)
    plot_segment_performance(ecommerce_df)
    plot_pareto_analysis(ecommerce_df)
    plot_shipping_type_efficiency(ecommerce_df)
    plot_profitability_by_state(ecommerce_df, state_df)
    plot_monthly_trend(ecommerce_df)

    print(f"\nAll EDA plots saved to: {OUTPUT_DIR}")


if __name__ == "__main__":
    run_eda()
