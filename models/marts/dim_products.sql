-- Grain: eine Zeile pro Produkt.
select
    p.product_id                                             as product_key,
    replace(coalesce(t.category_name_en, p.category_name, 'unknown'), '_', ' ') as category_name_en,
    coalesce(p.category_name, 'unknown')                     as category_name_pt,
    p.photos_qty,
    p.weight_g,
    p.length_cm * p.height_cm * p.width_cm                   as volume_cm3
from {{ ref('stg_products') }} p
left join {{ ref('stg_product_category_translation') }} t
    on t.category_name = p.category_name

