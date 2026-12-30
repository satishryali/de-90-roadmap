{# dbt-formatter-ignore #}
{% macro generate_database_name(custom_database_name, node) -%}
    {%- set demo_database = var('demo_database', none) -%}

    {%- if node.name == 'macro_practice' and demo_database -%}
        {{ demo_database }}
    {%- else -%}
        {{ dbt.generate_database_name(custom_database_name, node) }}
    {%- endif -%}
{%- endmacro -%}
