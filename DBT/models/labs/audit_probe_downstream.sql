{{ config(enabled=var('enable_labs'), materialized='view') }}

select deliberately_bad_amount
from {{ ref('audit_probe') }}
