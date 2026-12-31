{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ target.schema }}_{{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}

{% macro generate_alias_name(custom_alias_name, node) -%}
    {# The default macro preserves the version suffix on versioned models. #}
    {%- set lab_alias = var('naming_lab_alias', none) -%}
    {{ dbt.generate_alias_name(lab_alias if node.name == 'naming_probe' and lab_alias else custom_alias_name, node) }}
{%- endmacro %}

{% macro generate_database_name(custom_database_name, node) -%}
    {%- set lab_database = var('naming_lab_database', none) -%}
    {{ dbt.generate_database_name(lab_database if node.name == 'naming_probe' and lab_database else custom_database_name, node) }}
{%- endmacro %}
