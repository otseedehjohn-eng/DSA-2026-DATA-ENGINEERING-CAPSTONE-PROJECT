select
    row_number() over (order by p.product_id)::int as product_key,
    p.product_id,
    p.sku,
    p.product_name,
    coalesce(c.category_name, 'Uncategorized') as category_name,
    p.unit_price,
    p.cost_price,
    p.is_active
from {{ ref('stg_products') }} p
left join {{ ref('stg_categories') }} c
    on p.category_id = c.category_id
