-- Grain: eine Zeile pro Bestellposition.
-- Zahlungen stehen nur in fct_orders (Bestellebene). Sie werden nicht auf Positionen verteilt, sonst würden sie in Power BI doppelt gezählt.
select
    i.order_id,
    i.order_item_id,
    i.product_id                as product_key,
    i.seller_id                 as seller_key,
    o.customer_key,
    o.purchase_date_key,
    o.order_status,
    o.is_late,
    o.delivery_status,
    o.delivery_status_sort,
    o.review_score,
    i.price,
    i.freight_value,
    i.price + i.freight_value   as item_total
from {{ ref('stg_order_items') }} i
inner join {{ ref('fct_orders') }} o
    on o.order_id = i.order_id