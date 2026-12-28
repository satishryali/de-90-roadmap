select customer_id, tier, updated_at
from {{ source('raw', 'customers') }}
