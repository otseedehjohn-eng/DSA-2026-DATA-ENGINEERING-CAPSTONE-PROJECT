
  create view "retail_dw"."analytics"."stg_order_items__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        order_item_id::bigint as order_item_id,
        order_id::bigint as order_id,
        product_id::bigint as product_id,
        quantity::int as quantity,
        case
            when unit_price is not null and unit_price >= 0
                then round(unit_price::numeric, 2)
            else null
        end as unit_price,
        -- Normalize percentage values stored either as 0..1 (e.g. 0.15) or 0..100 (e.g. 15)
        case
            when discount_pct is null or discount_pct < 0 then 0::numeric(5, 4)
            when discount_pct > 1 and discount_pct <= 100 then round((discount_pct / 100.0)::numeric, 4)
            when discount_pct > 100 then 0::numeric(5, 4)
            else round(discount_pct::numeric, 4)
        end as discount_pct,
        created_at,
        updated_at,
        _loaded_at,
        row_number() over (
            partition by order_item_id
            order by updated_at desc nulls last, _loaded_at desc
        ) as rn
    from "retail_dw"."staging"."order_items"
    where order_item_id is not null
      and order_id is not null
      and product_id is not null
      and coalesce(quantity, 0) > 0
)

select
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_pct,
    created_at,
    updated_at,
    _loaded_at
from ranked
where rn = 1
  );