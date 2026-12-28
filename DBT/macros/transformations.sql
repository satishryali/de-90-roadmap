{% macro normalize_status(column_name) -%}
    {{ return(adapter.dispatch('normalize_status', 'retail_finance')(column_name)) }}
{%- endmacro %}

{% macro default__normalize_status(column_name) -%}
    upper(trim({{ column_name }}))
{%- endmacro %}

{% macro snowflake__normalize_status(column_name) -%}
    upper(trim({{ column_name }}, concat(' ', char(9), char(10), char(13))))
{%- endmacro %}

{% macro ingestion_watermark(relation) -%}
    (
        select coalesce(
            dateadd(day, -{{ var('ingestion_lookback_days') | int }}, max(loaded_at)),
            '1900-01-01'::timestamp_ntz
        )
        from {{ relation }}
    )
{%- endmacro %}
