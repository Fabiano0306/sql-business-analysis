"""Run every .sql file in queries/ against data/retail.db and save CSV results."""
import sqlite3
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]


def main() -> None:
    db = ROOT / "data" / "retail.db"
    if not db.exists():
        raise SystemExit("Database not found. Run: python src/build_db.py")
    (ROOT / "results").mkdir(exist_ok=True)
    with sqlite3.connect(db) as con:
        for sql_file in sorted((ROOT / "queries").glob("*.sql")):
            df = pd.read_sql_query(sql_file.read_text(), con)
            out = ROOT / "results" / (sql_file.stem + ".csv")
            df.to_csv(out, index=False)
            print(f"\n=== {sql_file.name} ({len(df)} rows) ===")
            print(df.head(15).to_string(index=False))
            print(f"saved -> {out.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
