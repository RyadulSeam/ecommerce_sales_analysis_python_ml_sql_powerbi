"""
07_postgresql_upload.py

Loads the raw ecommerce and US state reference CSVs into a PostgreSQL
database, and runs a verification query against the uploaded tables.

Requires a .env file (not committed to version control) with:
    DB_USERNAME=...
    DB_PASSWORD=...
    DB_HOST=...
    DB_PORT=...
    DB_NAME=...

Run from the /scripts directory:
    python 07_postgresql_upload.py
"""

import os
import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine
import psycopg2

BASE_DIR = os.path.join("..", "data", "raw_data")
ECOM_PATH = os.path.join(BASE_DIR, "ecommerce_data.csv")
STATE_PATH = os.path.join(BASE_DIR, "us_state_long_lat_codes.csv")


def get_engine():
    """Load DB credentials from .env and build a SQLAlchemy engine."""
    load_dotenv()
    username = os.getenv("DB_USERNAME")
    password = os.getenv("DB_PASSWORD")
    host = os.getenv("DB_HOST")
    port = os.getenv("DB_PORT")
    database = os.getenv("DB_NAME")

    engine = create_engine(f"postgresql+psycopg2://{username}:{password}@{host}:{port}/{database}")

    # Test the connection independently of SQLAlchemy before proceeding
    try:
        conn = psycopg2.connect(dbname=database, user=username, password=password, host=host, port=port)
        print("Connection successful!")
        conn.close()
    except Exception as e:
        print("Connection failed:", e)
        raise

    return engine


def upload_datasets(engine):
    """Load raw CSVs and upload them to PostgreSQL tables."""
    ecommerce_df = pd.read_csv(ECOM_PATH)
    state_df = pd.read_csv(STATE_PATH)

    ecommerce_df.to_sql("ecommerce_data", engine, if_exists="replace", index=False)
    state_df.to_sql("us_state_long_lat_codes", engine, if_exists="replace", index=False)

    print("Datasets successfully loaded into PostgreSQL tables "
          "'ecommerce_data' and 'us_state_long_lat_codes'")


def verify_upload(engine):
    """Run a sanity-check query against both uploaded tables."""
    check_ecom = pd.read_sql("SELECT * FROM ecommerce_data LIMIT 5;", engine)
    check_state = pd.read_sql("SELECT * FROM us_state_long_lat_codes LIMIT 5;", engine)

    print("Sample rows from ecommerce_data:\n", check_ecom)
    print("Sample rows from us_state_long_lat_codes:\n", check_state)


def run_postgresql_upload():
    engine = get_engine()
    upload_datasets(engine)
    verify_upload(engine)


if __name__ == "__main__":
    run_postgresql_upload()
