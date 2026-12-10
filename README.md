<p align="center">
  <img src="assets/f2dq-logo.svg" alt="f2dq" width="360"/>
</p>

<p align="center"><b>Data quality for dbt</b> — metrics, anomaly detection, schema changes and test history, as plain tables in your own warehouse.</p>

<p align="center">
  <a href="https://github.com/m7xlab/dbt-f2dq/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/m7xlab/dbt-f2dq/actions/workflows/ci.yml/badge.svg"/></a>
  <a href="https://github.com/m7xlab/dbt-f2dq/releases/latest"><img alt="release" src="https://img.shields.io/github/v/release/m7xlab/dbt-f2dq?color=E23A28&label=release"/></a>
  <img alt="dbt-core" src="https://img.shields.io/badge/dbt--core-1.12.x-F15D2F"/>
  <a href="LICENSE"><img alt="license" src="https://img.shields.io/badge/license-Apache--2.0-7E7E7D"/></a>
  <a href="https://fast2.dev"><img alt="part of fast2.dev" src="https://img.shields.io/badge/part%20of-fast2.dev-F68E55"/></a>
</p>

---

**f2dq** is a dbt package. Add it to your dbt project, mark the models you care about, and every run measures them: row counts, freshness, nulls and value ranges per table and column. It scores each metric against its own history, flags anomalies and schema changes, and keeps the result of every dbt test. Nothing leaves your warehouse — the results are ordinary tables next to your models.

f2dq is the data quality engine of the [fast2.dev Data Development Platform](https://fast2.dev), where the console turns these tables into a Data Quality dashboard. It works just as well on its own in any dbt project.

<p align="center">
  <img src="assets/f2dq-pipeline.svg" alt="f2dq pipeline: discover, measure, analyse, alert" width="100%"/>
</p>

## Features

| | |
|---|---|
| **Metrics** | Row count, freshness, min / max / avg / stddev, nulls, missing values, text lengths, boolean counts — per table and per column, over time |
| **Anomaly detection** | Modified z-score over a configurable look-back window; anomalies become alerts |
| **Schema changes** | Columns added, removed or changed type, recorded per run |
| **Test history** | Every dbt test result saved, so flaky and failing tests show up over time |
| **Table samples** | Small samples of monitored tables for quick inspection |
| **Metric tests** | `f2dq.assert_*` and `f2dq.metric_*` generic tests on any collected metric |
| **Macros** | Cleaning, deduplication, normalization and regex validation helpers for your own models |
| **Retention** | Old history pruned automatically after each run |

## Works with

| Warehouse | Status |
|---|---|
| **PostgreSQL** | ✅ Supported — full integration suite in CI on every pull request |
| **Google BigQuery** | ✅ Supported — runs in production on the fast2.dev platform |
| **Snowflake** | 🟡 Adapter macros included — not yet covered by CI |
| **Amazon Redshift** | 🟡 Adapter macros included — not yet covered by CI |
| **DuckDB** | ✅ Supported — full integration suite in CI on DuckDB 1.5 and 2.0 |
| **MotherDuck** | 🟡 Same macros as DuckDB — CI job ready, runs once a MotherDuck token is configured |

Requires **dbt-core 1.12.x** and `dbt-labs/dbt_utils` 1.4.1 or newer (pulled in automatically).

Using f2dq on Snowflake, Redshift or MotherDuck? Tell us how it went in an [issue](https://github.com/m7xlab/dbt-f2dq/issues) — reports from real warehouses are how these move to ✅.

## Quick start

**1. Install** — add the package to `packages.yml` and run `dbt deps`:

```yaml
packages:
  - tarball: https://github.com/m7xlab/dbt-f2dq/archive/refs/tags/v1.1.0.tar.gz
    name: f2dq
```

**2. Choose what to monitor** in `dbt_project.yml`:

```yaml
models:
  my_project:
    staging:
      +meta:
        f2dq_monitored: true
        f2dq_time_filter: created_at   # timestamp used to bucket metrics; null = whole table

vars:
  f2dq:save_test_history: true
  f2dq:store_table_samples: true
```

**3. Run it:**

```bash
dbt run --select package:f2dq
```

Results land in the `f2dq` and `f2dq_internal` schemas. Start with `f2dq_metrics`, `f2dq_anomalies` and `f2dq_alerts`.

### On DuckDB and MotherDuck

f2dq works with [dbt-duckdb](https://github.com/duckdb/dbt-duckdb) 1.11.1 or newer. A local DuckDB file needs nothing else:

```yaml
my_project:
  target: dev
  outputs:
    dev:
      type: duckdb
      path: warehouse.duckdb
      schema: analytics
```

For MotherDuck, install `dbt-duckdb[md]`, point `path` at your MotherDuck database and keep the token in the `MOTHERDUCK_TOKEN` environment variable:

```yaml
      path: "md:my_database"
```

f2dq monitors the tables in the database the profile points at.

### On fast2.dev

Turn on **Data quality** for the project in the console (or set `DATA_QUALITY: 'True'` in `dbt_airflow_variables.yml`). The platform adds an `f2dq_quality_checks` task to the DAG after your models and shows the results in the Data Quality dashboard. CI and BI sync skip f2dq — quality runs only in orchestration. See [Turn on data quality](https://fast2.dev/docs/how-to/people/turn-on-data-quality).

## Configuration

Model keys — set under `+meta` (or `config.meta`):

| Key | Purpose |
|---|---|
| `f2dq_monitored` | Monitor this model |
| `f2dq_time_filter` | Timestamp column used to bucket metrics (`null` = whole table) |
| `f2dq_metrics_groups` / `f2dq_metrics` | Which metrics to compute |
| `f2dq_columns` | Limit column-level metrics to these columns |
| `f2dq_anomaly_detector` | Anomaly detection settings, e.g. the z-score threshold |
| `f2dq_owners` | Owners notified about alerts |

Project vars use the `f2dq:` namespace:

| Var | Default | Purpose |
|---|---|---|
| `f2dq:save_test_history` | `false` | Store every dbt test result in `f2dq_test_history` |
| `f2dq:store_table_samples` | `false` | Keep small samples of monitored tables |
| `f2dq:anomaly_detection_look_back_days` | `30` | History used to score each metric |
| `f2dq:anomaly_detector` | modified z-score, threshold `3` | Detector and threshold |
| `f2dq:emit_global_metrics` | `true` | Also emit whole-table `global__<metric>` series |
| `f2dq:retention_days` | `null` (keep all) | Prune history older than this many days |

Default schemas are `f2dq` and `f2dq_internal`; override them under `models.f2dq`.

### Retention

With `f2dq:retention_days` set, an `on-run-end` hook deletes rows older than that from the accumulating tables after every run that builds f2dq models:

| Table | Age column |
|---|---|
| `f2dq_base_metrics` | `computed_on` |
| `f2dq_z_score` | `computed_on` |
| `f2dq_schema_changes` | `detected_time` |
| `f2dq_columns_over_time` | `detected_time` (the latest snapshot is always kept) |
| `f2dq_test_history` | `run_at` |

`f2dq_metrics`, `f2dq_anomalies` and `f2dq_alerts` are built from these tables and shrink with them. Keep retention at least as long as `f2dq:anomaly_detection_look_back_days`. Projects created by the fast2.dev console use `180`.

### Exports

`dbt run-operation` exports write JSON to `target/f2dq/` — `overview.json`, `monitored.json`, `alerts.json`, `tests_history.json`, `table_samples.json` — which the fast2.dev console reads.

## Documentation

- [f2dq on fast2.dev](https://fast2.dev/docs/modules/data-quality) — concepts, dashboard and reference
- [CHANGELOG](CHANGELOG.md)

## Contributing

Bug reports, warehouse test results and pull requests are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) covers the local setup, running the integration tests and adding support for a new warehouse.

## License

[Apache License 2.0](LICENSE). f2dq started as a fork of an Apache-licensed project — see [NOTICE](NOTICE) for attribution.
