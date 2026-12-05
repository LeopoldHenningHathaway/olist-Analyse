import os
from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine, text, types
from sqlalchemy.engine import URL

RAW_DIR = Path("data/raw")
SCHEMA = "raw"
SKIP = {"olist_geolocation_dataset"}

url = URL.create(
    "mssql+pyodbc",
    username=os.environ["AZURE_SQL_USER"],
    password=os.environ["AZURE_SQL_PASSWORD"],
    host=os.environ["AZURE_SQL_SERVER"],
    database=os.environ["AZURE_SQL_DB"],
    query={"driver": "ODBC Driver 18 for SQL Server", "Encrypt": "yes"},
)

engine = create_engine(
    url,
    fast_executemany=True,
)

def nvarchar_len(series: pd.Series) -> int:
    longest = series.str.len().max()
    return int(longest) if pd.notna(longest) and longest > 0 else 1

with engine.begin() as conn:
    conn.execute(text(f"IF SCHEMA_ID('{SCHEMA}') IS NULL EXEC('CREATE SCHEMA {SCHEMA}')"))

for csv_path in sorted(RAW_DIR.glob("*.csv")):
    if csv_path.stem in SKIP:
        continue
    table = csv_path.stem.removeprefix("olist_").removesuffix("_dataset")
    df = pd.read_csv(csv_path, dtype=str)
    dtypes = {col: types.NVARCHAR(nvarchar_len(df[col])) for col in df.columns}
    df.to_sql(
        table, engine, schema=SCHEMA, if_exists="replace",
        index=False, dtype=dtypes, chunksize=10_000,
    )
    print(f"{SCHEMA}.{table}: {len(df):,} Zeilen geladen")