# Changelog

## [v1.2.0] - 2026-12-10

Install:

```yaml
packages:
  - tarball: https://github.com/m7xlab/dbt-f2dq/archive/refs/tags/v1.2.0.tar.gz
    name: f2dq
```

- DuckDB support: column discovery from `information_schema`, DuckDB types, `quantile_cont` percentiles, `strftime`/`printf` formatting, global `regexp_replace`, `regexp_matches` for validation and a Unicode-aware replacement for `initcap`. Covered in CI on DuckDB 1.5.5 and 2.0.1.
- MotherDuck: uses the DuckDB macros; `f2dq_motherduck` profile and a CI job that runs the full suite against MotherDuck in a database created and dropped per run.
- Table samples skip tables with no text or numeric columns instead of failing with an empty `select`.
- BigQuery: `format_timestamp` used `%I` (12-hour clock) where minutes were meant; exported alert timestamps now read `HH:MM:SS`.

## [v1.1.0] - 2026-12-09

Install:

```yaml
packages:
  - tarball: https://github.com/m7xlab/dbt-f2dq/archive/refs/tags/v1.1.0.tar.gz
    name: f2dq
```

- Brand: f2dq logo, icon and social preview in the fast2.dev style (`assets/`).
- Requires dbt-core 1.12.x (`require-dbt-version: >=1.12.0, <2.0.0`).
- `dbt_utils` dependency is now a range (`>=1.4.1, <2.0.0`) instead of an exact pin, so it no longer clashes with the version a project pins itself.
- CI: yamllint, `dbt parse --warn-error` of the package and integration tests, and the Postgres suite on dbt-core 1.12.7 and the latest 1.12 patch.
- Integration tests use dbt 1.12 test syntax (`data_tests:` with `arguments:`).
- Docs: new README with a "Works with" warehouse table, CONTRIBUTING.md, bug report form.
- Repository: CODEOWNERS, protected `main`, conventional PR titles, gitleaks secret scan, CodeQL for workflows and PR Agent reviews.

## [v1.0.0] - 2026-11-30 — first beta release

- f2dq: data quality for dbt projects in fast2.dev (metrics, anomaly detection,
  schema changes, test history, table samples and notifications).
- Install in a dbt project's `packages.yml`:

  ```yaml
  packages:
    - tarball: https://github.com/m7xlab/dbt-f2dq/archive/refs/tags/v1.0.0.tar.gz
      name: f2dq
  ```
