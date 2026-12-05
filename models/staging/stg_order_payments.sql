select
    order_id,
    {{ to_int('payment_sequential') }}                   as payment_sequential,
    payment_type,
    {{ to_int('payment_installments') }}                 as payment_installments,
    try_cast(payment_value as decimal(10, 2))            as payment_value
from {{ source('olist_raw', 'order_payments') }}
