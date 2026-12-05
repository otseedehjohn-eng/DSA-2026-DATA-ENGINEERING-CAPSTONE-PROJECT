
  create view "retail_dw"."analytics"."stg_customers__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        customer_id::bigint as customer_id,
        initcap(nullif(regexp_replace(trim(first_name), '\s+', ' ', 'g'), '')) as first_name,
        initcap(nullif(regexp_replace(trim(last_name), '\s+', ' ', 'g'), '')) as last_name,
        lower(nullif(trim(email), '')) as email,
        nullif(regexp_replace(trim(phone), '\s+', ' ', 'g'), '') as phone,
        signup_date::date as signup_date,
        coalesce(is_active, true) as is_active,
        created_at,
        updated_at,
        _loaded_at,
        row_number() over (
            partition by customer_id
            order by updated_at desc nulls last, _loaded_at desc
        ) as rn
    from "retail_dw"."staging"."customers"
    where customer_id is not null
)

select
    customer_id,
    first_name,
    last_name,
    email,
    phone,
    signup_date,
    is_active,
    created_at,
    updated_at,
    _loaded_at
from ranked
where rn = 1
  );