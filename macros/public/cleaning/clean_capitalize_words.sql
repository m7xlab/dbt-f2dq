{% macro clean_capitalize_words(column_name) %}
    {{ adapter.dispatch('clean_capitalize_words', 'f2dq')(column_name) }}
{% endmacro %}

{% macro default__clean_capitalize_words(column_name) %}
    initcap( {{column_name}} )
{% endmacro %}

{% macro duckdb__clean_capitalize_words(column_name) %}
    array_to_string(
        list_transform(
            regexp_extract_all(lower({{column_name}}), '[\pL\pN]+|[^\pL\pN]+'),
            lambda word: upper(word[1]) || word[2:]
        ),
        ''
    )
{% endmacro %}
