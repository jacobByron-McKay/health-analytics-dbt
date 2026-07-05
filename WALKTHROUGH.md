# How it works — a plain-English tour

A tour of what each part of the project does and why. The project takes raw,
messy health records and turns them into clean, trustworthy tables that an analyst
or dashboard can rely on — and, crucially, it *tests* that they're correct.

## The one-paragraph version

Raw data is rarely usable as-is: columns are badly typed, names are inconsistent,
and one big table isn't the shape you want to analyse. This project uses **dbt** to
transform raw synthetic patient records into a tidy set of analytics tables, in
layers, with automated tests that catch broken data and documentation that explains
every field. It all runs on **DuckDB**, a database that lives in a single local
file — no cloud account needed.

## What "analytics engineering" and dbt are

Analytics engineering is the discipline of turning raw data into reliable,
well-modelled tables — the layer between "data landed somewhere" and "analysts can
trust it". **dbt** is the standard tool for it: you write each transformation as a
`SELECT` statement, dbt works out the dependencies between them, runs them in order,
and runs data tests against the results. You get version-controlled, tested,
documented SQL instead of a pile of ad-hoc queries.

## The shape of it

```
load_data.py   download the raw CSVs, load them into DuckDB as-is
models/staging one cleaned view per source table
models/marts   the analytics tables, built from staging
tests/         a custom data-quality check
```

## 1. Getting the raw data — `load_data.py`

Downloads the Synthea sample — realistic but **entirely synthetic** patient records,
so there's no privacy issue — and loads each CSV into DuckDB untouched, as text.
Loading raw data verbatim is deliberate: the raw tables stay a faithful copy of the
source, and all the cleaning happens in one well-defined place downstream.

## 2. The staging layer — `models/staging`

One model per source table (`stg_patients`, `stg_encounters`, and so on). These are
thin and boring on purpose: cast the text columns to real dates and numbers, rename
things to consistent names, and drop columns we don't want flowing downstream (the
patient names and identifiers, for instance). They're built as **views** — just
saved queries — because they're cheap and always reflect the latest raw data.

## 3. The marts layer — `models/marts`

This is where the useful tables get built, each with a clear **grain** (what one row
means):

- **`dim_patients`** — one row per patient: demographics plus derived fields like age
  (computed at a fixed snapshot date so results don't drift day to day), an age band,
  and a deceased flag.
- **`fct_encounters`** — one row per clinical encounter, with its date, duration and
  cost.
- **`patient_summary`** — one row per patient, rolling up how many encounters,
  conditions and medications they've had and their total cost. The kind of wide table
  a dashboard sits on.
- **`condition_prevalence`** — how common each condition is across the cohort.

Each model refers to others with dbt's `ref()` function, which is how dbt knows the
build order and can draw the lineage graph.

## 4. The tests — `models/*.yml` and `tests/`

This is what separates a pipeline you trust from one you hope about. dbt runs 23
checks every build:

- **Uniqueness and not-null** on every primary key (no duplicate or missing patients
  or encounters).
- A **relationships** test: every `patient_id` in the encounters fact must exist in
  the patient dimension — a real foreign-key check.
- **Accepted-values** tests: gender is only M or F, age band is one of the four
  expected buckets.
- A **singular test** (a hand-written query): no encounter may end before it starts.

`dbt build` runs the models and all these tests together; if any check fails, the
build fails — so bad data can't silently flow through.

## 5. The documentation — the `.yml` files

Every model and key column has a description. Running `dbt docs generate` turns those
into a browsable catalogue with a lineage diagram, so anyone can see what a table
means and where it came from without reading the SQL.

## What this demonstrates

The analytics-engineering toolkit: modelling raw data into layered, well-grained
tables; testing data quality automatically rather than eyeballing it; documenting the
models; and keeping the whole thing version-controlled and reproducible on a local
warehouse. It's the work that makes downstream analysis and dashboards trustworthy.

## Mini-glossary

- **dbt:** a tool for building tested, documented data transformations as SQL.
- **DuckDB:** a fast analytical database that runs in a single local file.
- **Staging / marts:** the thin cleaning layer, and the analytics tables built on top.
- **Model:** one transformation — a `SELECT` that dbt saves as a view or table.
- **Grain:** what a single row of a table represents (a patient, an encounter…).
- **ref():** how one model points at another, giving dbt the build order and lineage.
- **Generic / singular tests:** reusable checks (unique, not-null, relationships) and
  one-off hand-written data-quality queries.
- **Materialization:** whether a model is built as a view (a saved query) or a table.
