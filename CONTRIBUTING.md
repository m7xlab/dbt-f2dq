# Contributing to f2dq

Thanks for helping make f2dq better. Bug reports, results from running f2dq on your warehouse, docs fixes and pull requests are all welcome.

## Ways to help

- **Report a bug** — open an issue with the **Bug report** form. Include the warehouse, the dbt-core and adapter versions, and the failing command with its log.
- **Test a warehouse** — f2dq ships macros for Snowflake and Redshift that are not covered by CI yet. If you run it there, tell us what worked and what didn't. That is how a warehouse moves to "supported".
- **Suggest a feature** — open an issue with the **Feature request** form and describe the problem first, then the shape you have in mind.
- **Send a pull request** — for anything bigger than a small fix, open an issue first so we can agree on the approach.

## Local setup

You need Python 3.12, Docker and dbt-core 1.12.x.

```bash
git clone https://github.com/m7xlab/dbt-f2dq.git
cd dbt-f2dq
python -m venv .venv && source .venv/bin/activate
pip install "dbt-core~=1.12.0" "dbt-postgres~=1.11.0" -r integration_tests/requirements.txt
```

To try your changes in a real dbt project, point it at your checkout:

```yaml
packages:
  - local: /path/to/dbt-f2dq
```

## Checks

CI runs these jobs on every pull request; run them locally before you push.

| Check | Command |
|---|---|
| YAML lint | `make lint` |
| `dbt parse` of the package and the integration tests, warnings as errors | `make parse` |
| Integration tests on Postgres | `make test` |
| Integration tests on DuckDB | `make test-duckdb` |

`make test` starts a throwaway `postgres:17` container on port 5432 and removes it afterwards. The integration tests live in `integration_tests/` — a dbt project that installs this package, seeds data, runs f2dq and compares the results with expected seeds through `pytest`.

`make test-duckdb` needs `dbt-duckdb` installed (`pip install "dbt-duckdb~=1.11.1"`) and writes a throwaway `integration_tests/f2dq.duckdb`. A MotherDuck job also runs in CI when the repository has a `MOTHERDUCK_TOKEN` secret; it creates a database per run and drops it afterwards.

## Adding or fixing a warehouse

Warehouse-specific SQL goes through `adapter.dispatch`. A macro has a `default__` implementation and per-warehouse overrides such as `bigquery__`, `snowflake__`, `redshift__` or `duckdb__`:

```sql
{% macro my_helper(x) %}
    {{ return(adapter.dispatch('my_helper', 'f2dq')(x)) }}
{% endmacro %}

{% macro default__my_helper(x) %} ... {% endmacro %}
{% macro bigquery__my_helper(x) %} ... {% endmacro %}
```

To add a warehouse:

1. Find the macros with per-warehouse versions: `grep -rn "adapter.dispatch" macros/`.
2. Add a `<adapter>__` override wherever the default SQL does not work on your warehouse.
3. Add a profile for it in `profiles.yml` (credentials from environment variables only).
4. Run the integration tests against it: `cd integration_tests/python_tests && pytest --db <adapter>`.
5. Mention the result in your pull request and update the **Works with** table in the README.

## Pull requests

- Branch from `main`; keep each pull request focused on one change.
- Use [Conventional Commits](https://www.conventionalcommits.org/) for commit messages and the PR title: `feat:`, `fix:`, `docs:`, `chore:`, `ci:`, `test:`.
- Add or update integration tests for any behaviour change.
- Generic tests in YAML use `data_tests:` with their parameters nested under `arguments:` (dbt 1.12 style).
- Fill in the pull request template and link the issue (`Closes #123`).

## License

By contributing you agree that your work is licensed under the [Apache License 2.0](LICENSE), like the rest of the project. Participation is governed by the m7xlab [Code of Conduct](https://github.com/m7xlab/.github/blob/main/CODE_OF_CONDUCT.md).
