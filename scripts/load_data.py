"""Load the 9 Olist CSV files from data/ into MySQL.

Run sql/01_schema.sql first. If loading fails, nothing is saved, so you can
fix the problem and run this again.
"""
import sys
from pathlib import Path

import pandas as pd
from sqlalchemy import text

from db import get_engine

DATA = Path(__file__).resolve().parent.parent / "data"

# Parent tables come first so foreign keys are satisfied.
FILES = {
    "customers": "olist_customers_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "category_translation": "product_category_name_translation.csv",
    "products": "olist_products_dataset.csv",
    "orders": "olist_orders_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "order_payments": "olist_order_payments_dataset.csv",
    "order_reviews": "olist_order_reviews_dataset.csv",
    "geolocation": "olist_geolocation_dataset.csv",
}
ZIP_COLUMNS = {
    "customer_zip_code_prefix": str,
    "seller_zip_code_prefix": str,
    "geolocation_zip_code_prefix": str,
}  # text, so leading zeros survive


def main():
    missing = [f for f in FILES.values() if not (DATA / f).exists()]
    if missing:
        sys.exit("Missing from data/:\n  " + "\n  ".join(missing))

    with get_engine().begin() as conn:
        if conn.execute(text("SELECT COUNT(*) FROM customers")).scalar():
            sys.exit("The olist tables already contain data, so nothing was loaded.")
        for table, filename in FILES.items():
            # utf-8-sig removes the hidden marker at the start of the translation file
            df = pd.read_csv(DATA / filename, dtype=ZIP_COLUMNS, encoding="utf-8-sig")
            df.to_sql(table, conn, if_exists="append", index=False, chunksize=5000)
            loaded = conn.execute(text(f"SELECT COUNT(*) FROM {table}")).scalar()
            if loaded != len(df):
                sys.exit(f"{table}: file has {len(df)} rows but {loaded} were loaded")
            print(f"{table:<22}{loaded:>10,} rows")
    print("Done.")


if __name__ == "__main__":
    main()
