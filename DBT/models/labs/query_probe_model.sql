{{ config(enabled=var('enable_labs'), materialized='view') }}

{% do query_probe() %}

select 1 as probe
