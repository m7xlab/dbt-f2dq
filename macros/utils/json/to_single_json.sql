{% macro to_json_string_value_or_null(column) %}
    (
        case 
            when {{ column }} is null then 'null'
            else '"' ||
                regexp_replace(
                    replace(cast({{ column }} as {{ string_type() }}), '"', {{ escape_seq_for_json('"') }}),
                    '\n', {{ quote_new_line() }} {{ f2dq.regexp_replace_all_flag() }}
                ) || '"'
        end
    )
{% endmacro %}

{% macro to_single_json(columns) %}
    '{' ||
    {%- for column in columns %}
        '"{{ column }}": ' ||
        {{ to_json_string_value_or_null(column) }}
        {%- if not loop.last %} || ',' || {%- endif %}
    {%- endfor %}
    || '}'
{% endmacro %}

{% macro regexp_replace_all_flag() %}
    {{- adapter.dispatch('regexp_replace_all_flag', 'f2dq')() -}}
{% endmacro %}

{% macro default__regexp_replace_all_flag() %}{% endmacro %}

{% macro postgres__regexp_replace_all_flag() %}, 'g'{% endmacro %}

{% macro duckdb__regexp_replace_all_flag() %}, 'g'{% endmacro %}
