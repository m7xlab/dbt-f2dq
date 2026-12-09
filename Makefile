PG_CONTAINER = f2dq-test-postgres
export DBT_PROFILES_DIR = $(CURDIR)

.PHONY: help lint parse test ci

help:
	@echo "make lint    YAML lint"
	@echo "make parse   dbt parse of the package and integration tests (warnings as errors)"
	@echo "make test    integration tests on a throwaway Postgres container"
	@echo "make ci      all of the above"

lint:
	yamllint -s .

parse:
	dbt deps
	dbt parse --warn-error --no-partial-parse
	cd integration_tests && dbt deps && dbt parse --warn-error --no-partial-parse

test:
	docker run -d --rm --name $(PG_CONTAINER) -e POSTGRES_PASSWORD=postgres -p 5432:5432 postgres:17
	until docker exec $(PG_CONTAINER) pg_isready -U postgres >/dev/null 2>&1; do sleep 1; done
	cd integration_tests && dbt deps && cd python_tests && pytest --db postgres --source_schema dq; \
	status=$$?; docker rm -f $(PG_CONTAINER) >/dev/null; exit $$status

ci: lint parse test
