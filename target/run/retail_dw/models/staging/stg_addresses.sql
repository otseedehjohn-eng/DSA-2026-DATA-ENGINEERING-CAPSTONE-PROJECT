
  create view "retail_dw"."analytics"."stg_addresses__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        address_id::bigint as address_id,
        customer_id::bigint as customer_id,
        lower(nullif(trim(address_type), '')) as address_type,
        nullif(regexp_replace(trim(address_line), '\s+', ' ', 'g'), '') as address_line,
        initcap(nullif(regexp_replace(trim(city), '\s+', ' ', 'g'), '')) as city,
        upper(nullif(regexp_replace(trim(state), '\s+', ' ', 'g'), '')) as state,
        upper(nullif(regexp_replace(trim(country), '\s+', ' ', 'g'), '')) as country,
        nullif(trim(postal_code), '') as postal_code,
        coalesce(is_default, false) as is_default,
        created_at,
        updated_at,
        _loaded_at,
        row_number() over (
            partition by address_id
            order by updated_at desc nulls last, _loaded_at desc
        ) as rn
    from "retail_dw"."staging"."addresses"
    where address_id is not null
)

select
    address_id,
    customer_id,
    coalesce(address_type, 'unknown') as address_type,
    address_line,
    city,
    state,
    country,
    postal_code,
    is_default,
    created_at,
    updated_at,
    _loaded_at
from ranked
where rn = 1
  );