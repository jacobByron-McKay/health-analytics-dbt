"""Download the public Synthea synthetic-patient sample and load it into DuckDB.

Synthea generates realistic but entirely synthetic health records - no real
patients - so it's safe to model openly. We pull the sample CSV bundle once into
``data/`` (gitignored) and load the raw tables into a local DuckDB database that
dbt then transforms. Reproducible: fixed URL, no credentials.

Everything is loaded as text on purpose - casting and cleaning is the staging
layer's job, which keeps the raw tables a faithful copy of the source.
"""

import io
import zipfile
from pathlib import Path

import duckdb
import requests

ROOT = Path(__file__).resolve().parent
RAW = ROOT / "data" / "raw"
DB = ROOT / "data" / "health.duckdb"
URL = "https://synthetichealth.github.io/synthea-sample-data/downloads/latest/synthea_sample_data_csv_latest.zip"
TABLES = ["patients", "encounters", "conditions", "medications", "observations",
          "procedures", "immunizations", "careplans", "organizations"]


def download() -> None:
    RAW.mkdir(parents=True, exist_ok=True)
    if all((RAW / f"{t}.csv").exists() for t in TABLES):
        return
    resp = requests.get(URL, timeout=180)
    resp.raise_for_status()
    archive = zipfile.ZipFile(io.BytesIO(resp.content))
    for name in archive.namelist():
        base = name.rsplit("/", 1)[-1]
        if base.endswith(".csv") and base[:-4] in TABLES:
            (RAW / base).write_bytes(archive.read(name))


def load() -> None:
    con = duckdb.connect(str(DB))
    con.execute("CREATE SCHEMA IF NOT EXISTS raw")
    for table in TABLES:
        con.execute(
            f"CREATE OR REPLACE TABLE raw.{table} AS "
            "SELECT * FROM read_csv_auto(?, header=true, all_varchar=true)",
            [str(RAW / f"{table}.csv")])
        rows = con.execute(f"SELECT count(*) FROM raw.{table}").fetchone()[0]
        print(f"  raw.{table}: {rows} rows")
    con.close()


if __name__ == "__main__":
    download()
    load()
    print(f"loaded -> {DB}")
