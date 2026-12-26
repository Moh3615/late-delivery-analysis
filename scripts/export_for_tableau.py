"""Export both views to CSV (Tableau Public cannot connect to MySQL)."""
from pathlib import Path

import pandas as pd

from db import get_engine

OUT = Path(__file__).resolve().parent.parent / "outputs"

engine = get_engine()
for view in ("v_order_delivery", "v_seller_category_delivery"):
    df = pd.read_sql(f"SELECT * FROM {view}", engine)
    path = OUT / f"{view[2:]}.csv"
    df.to_csv(path, index=False)
    print(f"{path.name}: {len(df):,} rows")
