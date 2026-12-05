
  create view "retail_dw"."analytics"."stg_products__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        product_id::bigint as product_id,
        category_id::int as category_id,
        upper(nullif(trim(sku), '')) as sku,
        nullif(regexp_replace(trim(product_name), '\s+', ' ', 'g'), '') as product_name,
        case
            when unit_price is not null and unit_price >= 0
                then round(unit_price::numeric, 2)
            else null
        end as unit_price,
        case
            when cost_price is not null and cost_price >= 0
                then round(cost_price::numeric, 2)
            else null
        end as cost_price,
        coalesce(is_active, true) as is_active,
        created_at,
        updated_at,
        _loaded_at,
        row_number() over (
            partition by product_id
            order by updated_at desc nulls last, _loaded_at desc
        ) as rn
    from "retail_dw"."staging"."products"
    where product_id is not null
)

select
    product_id,
    category_id,
    sku,
    coalesce(product_name, 'Unnamed Product') as product_name,
    coalesce(unit_price, 0.00::numeric(12, 2)) as unit_price,
    coalesce(cost_price, 0.00::numeric(12, 2)) as cost_price,
    is_active,
    created_at,
    updated_at,
    _loaded_at
from ranked
where rn = 1
  );