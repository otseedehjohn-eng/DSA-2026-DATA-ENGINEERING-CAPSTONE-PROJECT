
  create view "retail_dw"."analytics"."stg_orders__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        order_id::bigint as order_id,
        customer_id::bigint as customer_id,
        shipping_address_id::bigint as shipping_address_id,
        order_date::timestamptz as order_date,
        case
            when lower(trim(status)) in ('canceled', 'cancelled') then 'cancelled'
            else coalesce(nullif(lower(trim(status)), ''), 'unknown')
        end as order_status,
        case
            when total_amount is not null and total_amount >= 0
                then round(total_amount::numeric, 2)
            else null
        end as total_amount,
        created_at,
        updated_at,
        _loaded_at,
        row_number() over (
            partition by order_id
            order by updated_at desc nulls last, _loaded_at desc
        ) as rn
    from "retail_dw"."staging"."orders"
    where order_id is not null
)

select
    order_id,
    customer_id,
    shipping_address_id,
    order_date,
    order_status,
    total_amount,
    created_at,
    updated_at,
    _loaded_at
from ranked
where rn = 1
  );