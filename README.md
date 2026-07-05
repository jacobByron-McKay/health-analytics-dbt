# Health analytics with dbt — a tested, documented transformation pipeline

An analytics-engineering project: take messy raw health records and turn them into
clean, tested, documented analytics tables with **dbt** on a local **DuckDB**
warehouse. Raw synthetic-patient CSVs come in; well-modelled staging and mart
tables — with data tests and column documentation — come out.

*One of a set of portfolio projects that demonstrate, on public data, techniques
I apply in professional senior data-science work; work data is confidential, so
these examples use open datasets.*

## The pipeline

```
raw Synthea CSVs                staging (views, cleaned/typed)      marts (tables)
  patients        ─┐            stg_patients                        dim_patients
  encounters       ├─ load ──▶  stg_encounters      ──── ref ──▶    fct_encounters
  conditions       │            stg_conditions                      patient_summary
  medications      │            stg_medications                     condition_prevalence
  observations    ─┘            stg_observations
```

Two layers, on purpose. **Staging** models are thin: one per source table, casting
types and renaming columns, materialized as views. **Marts** are the analytics
tables built by joining and aggregating staging models — a patient dimension, an
encounter fact, a per-patient rollup, and a condition-prevalence summary. Every
`ref()` between models gives dbt the lineage graph.

## What it demonstrates

- **Layered modelling** (staging → marts) with a clear grain for each table.
- **Data tests** — 23 of them: uniqueness and not-null on keys, a foreign-key
  **relationships** test between the fact and the dimension, **accepted-values**
  tests on categoricals, and a **singular** test asserting no encounter ends before
  it begins. `dbt build` runs the models and every test together.
- **Documentation** — every model and key column is described in YAML, so
  `dbt docs generate` produces a browsable data catalogue with lineage.
- **Reproducible, warehouse-agnostic SQL** — runs on a local DuckDB file with no
  cloud account; the same models would run on Snowflake/BigQuery by swapping the
  profile.
- **Sensible raw handling** — raw tables are loaded verbatim as text and cleaned in
  staging, and source identifiers/PII-shaped fields are dropped at the boundary.

## The models

| Model | Layer | Grain | Notes |
| --- | --- | --- | --- |
| `stg_*` | staging | source row | cast + rename, materialized as views |
| `dim_patients` | mart | patient | demographics, age at snapshot, age band, deceased flag |
| `fct_encounters` | mart | encounter | dates, duration, cost |
| `patient_summary` | mart | patient | rollup of encounters, conditions, medications |
| `condition_prevalence` | mart | condition | share of patients who have ever had each condition |

## Running it

```
python -m venv .venv
.venv/Scripts/pip install -r requirements.txt   # Linux/macOS: .venv/bin/pip
python load_data.py                 # download Synthea sample -> DuckDB (data/, gitignored)
dbt build --profiles-dir .          # run all models + tests
dbt docs generate --profiles-dir .  # build the documentation site
```

`dbt build` should finish green: 9 models, 23 tests, PASS.

## Data

[Synthea](https://synthetichealth.github.io/synthea-sample-data/) synthetic patient
records — realistic but **entirely synthetic** (no real people), so they can be
modelled openly. The sample bundle (113 patients and their encounters, conditions,
medications and observations) is downloaded at runtime into `data/` (gitignored).
A demonstration, not a clinical dataset.

## A note on tooling

This project was built with AI assistance. I used AI tools as a coding and
research assistant to accelerate the build — the modern, AI-augmented workflow I
use in my day-to-day analytics work. I directed the design decisions and reviewed
and validated the results.
