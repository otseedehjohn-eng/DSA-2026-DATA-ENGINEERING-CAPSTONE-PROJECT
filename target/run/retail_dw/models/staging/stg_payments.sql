
  create view "retail_dw"."analytics"."stg_payments__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        payment_id::bigint as payment_id,
        order_id::bigint as order_id,
        lower(coalesce(nullif(regexp_replace(trim(payment_method), '\s+', '_', 'g'), ''), 'unknown')) as payment_method,
        lower(coalesce(nullif(trim(payment_status), ''), 'unknown')) as payment_status,
        case
            when amount is not null and amount >= 0
                then round(amount::numeric, 2)
            else null
        end as amount,
        nullif(trim(transaction_ref), '') as transaction_ref,
        paid_at::timestamptz as paid_at,
        created_at,
        updated_at,
        _loaded_at,
        row_number() over (
            partition by payment_id
            order by updated_at desc nulls last, _loaded_at desc
        ) as rn
    from "retail_dw"."staging"."payments"
    where payment_id is not null
)

select
    payment_id,
    order_id,
    payment_method,
    payment_status,
    amount,
    transaction_ref,
    paid_at,
    created_at,
    updated_at,
    _loaded_at
from ranked
where rn = 1
  );