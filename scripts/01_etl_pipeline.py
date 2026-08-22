"""
01_etl_pipeline.py

"""

import os
import pandas as pd
import numpy as np

# --------------------------------------------------------------------------
# Paths
# --------------------------------------------------------------------------
BASE_DIR = os.path.join("..", "data")
RAW_ECOM_PATH = os.path.join(BASE_DIR, "raw_data", "ecommerce_data.csv")
RAW_STATE_PATH = os.path.join(BASE_DIR, "raw_data", "us_state_long_lat_codes.csv")
CLEANED_ECOM_PATH = os.path.join(BASE_DIR, "cleaned_data", "ecommerce_cleaned.csv")
CLEANED_STATE_PATH = os.path.join(BASE_DIR, "cleaned_data", "states_cleaned.csv")

CATEGORICAL_COLS = [
    "category_name", "product_name", "customer_segment", "customer_city",
    "customer_state", "customer_country", "customer_region",
    "delivery_status", "shipping_type",
]
NUMERIC_COLS = [
    "days_for_shipment_scheduled", "days_for_shipment_real",
    "order_item_discount", "sales_per_order", "order_quantity", "profit_per_order",
]


def load_raw_data():
    """Load the two raw CSV sources."""
    try:
        ecommerce_df = pd.read_csv(RAW_ECOM_PATH, delimiter=",")
        state_df = pd.read_csv(RAW_STATE_PATH, delimiter=",")
    except FileNotFoundError as e:
        raise FileNotFoundError(f"Missing file: {e}")

    print(f"Ecommerce data loaded: {ecommerce_df.shape}")
    print(f"State codes data loaded: {state_df.shape}")
    return ecommerce_df, state_df


def clean_columns(df: pd.DataFrame) -> pd.DataFrame:
    """Standardize column names: strip, lowercase, replace spaces, drop parens."""
    df.columns = (
        df.columns.str.strip()
        .str.lower()
        .str.replace(" ", "_")
        .str.replace(r"[()]", "", regex=True)
    )
    return df


def handle_missing_values(ecommerce_df: pd.DataFrame, state_df: pd.DataFrame):
    for col in CATEGORICAL_COLS:
        if col in ecommerce_df.columns:
            ecommerce_df[col] = ecommerce_df[col].fillna("Unknown")

    for col in NUMERIC_COLS:
        if col in ecommerce_df.columns:
            ecommerce_df[col] = ecommerce_df[col].fillna(0)

    state_df[["latitude", "longitude"]] = state_df[["latitude", "longitude"]].fillna(0)
    print("Missing values handled")
    return ecommerce_df, state_df


def parse_mixed_dates(series: pd.Series) -> pd.Series:
    s = series.astype(str)
    is_slash_format = s.str.contains("/")

    parsed = pd.Series(pd.NaT, index=s.index, dtype="datetime64[ns]")
    parsed.loc[is_slash_format] = pd.to_datetime(
        s.loc[is_slash_format], format="%m/%d/%Y", errors="coerce"
    )
    parsed.loc[~is_slash_format] = pd.to_datetime(
        s.loc[~is_slash_format], format="%d-%m-%Y", errors="coerce"
    )
    return parsed


def convert_data_types(ecommerce_df: pd.DataFrame, state_df: pd.DataFrame):
    """Apply the fixed date parser and standard numeric type conversions."""
    ecommerce_df["order_date"] = parse_mixed_dates(ecommerce_df["order_date"])
    ecommerce_df["ship_date"] = parse_mixed_dates(ecommerce_df["ship_date"])

    print("Unparsed order_date rows:", ecommerce_df["order_date"].isna().sum())
    print("Unparsed ship_date rows:", ecommerce_df["ship_date"].isna().sum())

    ecommerce_df["order_item_discount"] = ecommerce_df["order_item_discount"].astype(float)
    ecommerce_df["sales_per_order"] = ecommerce_df["sales_per_order"].astype(float)
    ecommerce_df["order_quantity"] = ecommerce_df["order_quantity"].astype(int)
    ecommerce_df["profit_per_order"] = ecommerce_df["profit_per_order"].astype(float)

    state_df["latitude"] = state_df["latitude"].astype(float)
    state_df["longitude"] = state_df["longitude"].astype(float)

    print("Data types converted")
    return ecommerce_df, state_df


def engineer_features(ecommerce_df: pd.DataFrame) -> pd.DataFrame:
    # Shipment delay: positive = shipped later than scheduled, negative = shipped early
    ecommerce_df["shipment_delay"] = (
        ecommerce_df["days_for_shipment_real"] - ecommerce_df["days_for_shipment_scheduled"]
    )

    # Profit margin (guards against division by zero on any $0 orders)
    ecommerce_df["profit_margin"] = np.where(
        ecommerce_df["sales_per_order"] > 0,
        ecommerce_df["profit_per_order"] / ecommerce_df["sales_per_order"],
        0,
    )

    # Delivery flag
    ecommerce_df["late_delivery_flag"] = ecommerce_df["delivery_status"].apply(
        lambda x: 1 if "Late" in str(x) else 0
    )

    # Order month, used for the seasonality trend chart in EDA
    ecommerce_df["order_month"] = ecommerce_df["order_date"].dt.to_period("M").astype(str)

    # Discount rate (discount as a % of sale value), used in the profitability model
    ecommerce_df["discount_rate"] = np.where(
        ecommerce_df["sales_per_order"] > 0,
        ecommerce_df["order_item_discount"] / ecommerce_df["sales_per_order"],
        0,
    )

    print("Feature engineering completed")
    return ecommerce_df


def save_cleaned_data(ecommerce_df: pd.DataFrame, state_df: pd.DataFrame):
    """Persist cleaned datasets to data/cleaned_data/."""
    os.makedirs(os.path.dirname(CLEANED_ECOM_PATH), exist_ok=True)
    ecommerce_df.to_csv(CLEANED_ECOM_PATH, index=False)
    state_df.to_csv(CLEANED_STATE_PATH, index=False)

    print(f"Cleaned ecommerce dataset saved to: {CLEANED_ECOM_PATH}")
    print(f"Cleaned state codes dataset saved to: {CLEANED_STATE_PATH}")
    print("Final ecommerce shape:", ecommerce_df.shape)
    print("Final state shape:", state_df.shape)


def run_etl_pipeline() -> pd.DataFrame:
    ecommerce_df, state_df = load_raw_data()
    print(ecommerce_df.shape)
    print(ecommerce_df.columns)
    ecommerce_df.info()
    state_df.info()

    ecommerce_df = clean_columns(ecommerce_df)
    state_df = clean_columns(state_df)
    print("Column names standardized")

    ecommerce_df, state_df = handle_missing_values(ecommerce_df, state_df)
    ecommerce_df, state_df = convert_data_types(ecommerce_df, state_df)
    ecommerce_df = engineer_features(ecommerce_df)
    save_cleaned_data(ecommerce_df, state_df)

    return ecommerce_df


if __name__ == "__main__":
    run_etl_pipeline()
