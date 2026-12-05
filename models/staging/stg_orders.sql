select
    order_id,
    customer_id,
    order_status,
    try_cast(order_purchase_timestamp as datetime2(0))      as purchased_at,
    try_cast(order_approved_at as datetime2(0))             as approved_at,
    try_cast(order_delivered_carrier_date as datetime2(0))  as shipped_at,
    try_cast(order_delivered_customer_date as datetime2(0)) as delivered_at,
    try_cast(order_estimated_delivery_date as datetime2(0)) as estimated_delivery_at
from {{ source('olist_raw', 'orders') }}
