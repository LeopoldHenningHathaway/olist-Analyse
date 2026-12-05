select
    order_id,
    {{ to_int('order_item_id') }}                        as order_item_id,
    product_id,
    seller_id,
    try_cast(shipping_limit_date as datetime2(0))        as shipping_limit_at,
    try_cast(price as decimal(10, 2))                    as price,
    try_cast(freight_value as decimal(10, 2))            as freight_value
from {{ source('olist_raw', 'order_items') }}
