"""Download the UCI Online Retail II dataset and build a clean SQLite database.

Source: UCI Machine Learning Repository, "Online Retail II"
https://archive.ics.uci.edu/dataset/502/online+retail+ii
Real transactions from a UK-based online retailer, Dec 2009 - Dec 2011.
"""
import sqlite3
import urllib.request
import zipfile
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
URL = "https://archive.ics.uci.edu/static/public/502/online+retail+ii.zip"


def download() -> Path:
    DATA.mkdir(exist_ok=True)
    zip_path = DATA / "online_retail_ii.zip"
    if not zip_path.exists():
        print("Downloading dataset from UCI...")
        urllib.request.urlretrieve(URL, zip_path)
    with zipfile.ZipFile(zip_path) as z:
        xlsx = [n for n in z.namelist() if n.endswith(".xlsx")][0]
        z.extract(xlsx, DATA)
    return DATA / xlsx


def main() -> None:
    xlsx = download()
    print("Reading sheets (this can take a minute)...")
    frames = pd.read_excel(xlsx, sheet_name=None)
    df = pd.concat(frames.values(), ignore_index=True)
    print(f"Raw rows: {len(df):,}")

    df.columns = [c.strip().lower().replace(" ", "_") for c in df.columns]
    df = df.rename(columns={"customer_id": "customer_id", "invoice": "invoice",
                            "stockcode": "stock_code", "invoicedate": "invoice_date"})
    df["invoice_date"] = pd.to_datetime(df["invoice_date"])
    df["is_cancellation"] = df["invoice"].astype(str).str.startswith("C").astype(int)
    df["revenue"] = df["quantity"] * df["price"]
    df = df.drop_duplicates()
    df["customer_id"] = df["customer_id"].astype("Int64")

    db_path = DATA / "retail.db"
    if db_path.exists():
        db_path.unlink()
    with sqlite3.connect(db_path) as con:
        df.to_sql("transactions", con, index=False)
        con.execute("CREATE INDEX idx_txn_date ON transactions(invoice_date)")
        con.execute("CREATE INDEX idx_txn_customer ON transactions(customer_id)")
        con.execute("CREATE INDEX idx_txn_invoice ON transactions(invoice)")
    print(f"Database ready: {db_path} ({len(df):,} rows)")
    print(df[["invoice_date"]].agg(["min", "max"]).to_string())


if __name__ == "__main__":
    main()
