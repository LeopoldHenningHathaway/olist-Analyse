select
    seller_id,
    right('00000' + seller_zip_code_prefix, 5) as zip_code_prefix,
    seller_city                                as city,
    seller_state                               as state
from {{ source('olist_raw', 'sellers') }}
