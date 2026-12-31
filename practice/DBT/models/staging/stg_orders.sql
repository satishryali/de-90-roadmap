select order_id, customer_id, status_code, amount, order_date, loaded_at
from {{ source('retail','orders') }}
