{{ config(enabled=var('enable_labs'), materialized='view', schema='marts') }}

select
    '{{ target.name }}' as target_name,
    '{{ this.identifier }}' as relation_name,
    '{{ var("naming_lab_label", "retail") | replace("'", "''") }}' as lab_label,
    '{{ env_var("DBT_LAB_LABEL", "local") | replace("'", "''") }}' as execution_context
