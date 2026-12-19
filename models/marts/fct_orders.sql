-- Grain: eine Zeile pro Bestellung.
with orders as (
    select * from {{ ref('stg_orders') }}
),

customers as (
    select customer_id, customer_unique_id
    from {{ ref('stg_customers') }}
),

items as (
    select
        order_id,
        count(*)                  as item_count,
        count(distinct seller_id) as seller_count,
        sum(price)                as items_revenue,
        sum(freight_value)        as freight_value
    from {{ ref('stg_order_items') }}
    group by order_id
),

payments as (
    select
        order_id,
        sum(payment_value)        as payment_value,
        max(payment_installments) as max_installments
    from {{ ref('stg_order_payments') }}
    group by order_id
),

main_payment as (
    select order_id, payment_type
    from (
        select
            order_id,
            payment_type,
            row_number() over (
                partition by order_id
                order by payment_value desc, payment_sequential
            ) as rn
        from {{ ref('stg_order_payments') }}
    ) ranked
    where rn = 1
),

latest_review as (
    select order_id, review_score
    from (
        select
            order_id,
            review_score,
            row_number() over (
                partition by order_id
                order by created_at desc, answered_at desc
            ) as rn
        from {{ ref('stg_order_reviews') }}
    ) ranked
    where rn = 1
)

select
    o.order_id,
    c.customer_unique_id                                   as customer_key,
    cast(convert(char(8), o.purchased_at, 112) as int)     as purchase_date_key,
    o.order_status,
    o.purchased_at,
    o.delivered_at,
    o.estimated_delivery_at,
    datediff(day, o.purchased_at, o.delivered_at)          as delivery_days,
    datediff(day, o.purchased_at, o.estimated_delivery_at) as estimated_delivery_days,
    datediff(day, o.estimated_delivery_at, o.delivered_at) as days_vs_estimate,
    case
        when o.delivered_at is null then null
        when datediff(day, o.estimated_delivery_at, o.delivered_at) > 0 then 1
        else 0
    end                                                    as is_late,
    case
        when o.delivered_at is null then N'Nicht geliefert'
        when datediff(day, o.estimated_delivery_at, o.delivered_at) <= 0 then N'Pünktlich'
        when datediff(day, o.estimated_delivery_at, o.delivered_at) <= 3 then N'1-3 Tage zu spät'
        when datediff(day, o.estimated_delivery_at, o.delivered_at) <= 7 then N'4-7 Tage zu spät'
        else N'8+ Tage zu spät'
    end                                                    as delivery_status,
    case
        when o.delivered_at is null then 5
        when datediff(day, o.estimated_delivery_at, o.delivered_at) <= 0 then 1
        when datediff(day, o.estimated_delivery_at, o.delivered_at) <= 3 then 2
        when datediff(day, o.estimated_delivery_at, o.delivered_at) <= 7 then 3
        else 4
    end                                                    as delivery_status_sort,
    coalesce(i.item_count, 0)                              as item_count,
    coalesce(i.seller_count, 0)                            as seller_count,
    coalesce(i.items_revenue, 0)                           as items_revenue,
    coalesce(i.freight_value, 0)                           as freight_value,
    coalesce(p.payment_value, 0)                           as payment_value,
    p.max_installments,
    mp.payment_type                                        as main_payment_type,
    r.review_score
from orders o
left join customers c     on c.customer_id = o.customer_id
left join items i         on i.order_id = o.order_id
left join payments p      on p.order_id = o.order_id
left join main_payment mp on mp.order_id = o.order_id
left join latest_review r on r.order_id = o.order_id