
  
    

  create  table "retail_dw"."analytics"."dim_customer__dbt_tmp"
  
  
    as
  
  (
    with primary_address as (
    select
        customer_id,
        city,
        state,
        country,
        row_number() over (
            partition by customer_id
            order by
                is_default desc,
                case when address_type = 'shipping' then 0 else 1 end,
                updated_at desc nulls last,
                address_id desc
        ) as rn
    from "retail_dw"."analytics"."stg_addresses"
),

customer_address as (
    select
        customer_id,
        city,
        state,
        country
    from primary_address
    where rn = 1
)

select
    row_number() over (order by c.customer_id)::int as customer_key,
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    a.city,
    a.state,
    coalesce(sr.region, 'Other') as region,
    a.country,
    c.signup_date,
    c.is_active
from "retail_dw"."analytics"."stg_customers" c
left join customer_address a
    on c.customer_id = a.customer_id
left join "retail_dw"."analytics"."state_region" sr
    on upper(trim(a.state)) = sr.state_code
    or upper(trim(a.state)) = upper(sr.state_name)
  );
  