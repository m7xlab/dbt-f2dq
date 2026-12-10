{% macro duckdb__escape_seq_for_json(chr) %}{{ f2dq.postgres__escape_seq_for_json(chr) }}{% endmacro %}
