-- Grain: eine Zeile pro Person (customer_unique_id).
-- Ort = Wohnort der jeweils letzten Bestellung.
with customers as (
    select * from {{ ref('stg_customers') }}
),

orders as (
    select customer_id, purchased_at from {{ ref('stg_orders') }}
),

joined as (
    select
        c.customer_unique_id,
        c.zip_code_prefix,
        c.city,
        c.state,
        row_number() over (
            partition by c.customer_unique_id
            order by o.purchased_at desc
        )                                                          as rn,
        count(o.purchased_at) over (partition by c.customer_unique_id) as order_count,
        min(o.purchased_at) over (partition by c.customer_unique_id)   as first_order_at
    from customers c
    left join orders o on o.customer_id = c.customer_id
)

select
    customer_unique_id as customer_key,
    zip_code_prefix,
    city,
    state,
    order_count,
    first_order_at
from joined
where rn = 1