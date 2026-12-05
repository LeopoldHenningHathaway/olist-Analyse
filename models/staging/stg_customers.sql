select
    customer_id,
    customer_unique_id,
    right('00000' + customer_zip_code_prefix, 5) as zip_code_prefix,
    customer_city                                as city,
    customer_state                               as state
from {{ source('olist_raw', 'customers') }}
