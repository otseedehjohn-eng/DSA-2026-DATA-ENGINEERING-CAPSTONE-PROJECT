
  create view "retail_dw"."analytics"."stg_categories__dbt_tmp"
    
    
  as (
    with ranked as (
    select
        category_id::int as category_id,
        nullif(regexp_replace(trim(category_name), '\s+', ' ', 'g'), '') as category_name,
        nullif(trim(description), '') as description,
        created_at,
        updated_at,
        _loaded_at,
        row_number() over (
            partition by category_id
            order by updated_at desc nulls last, _loaded_at desc
        ) as rn
    from "retail_dw"."staging"."categories"
    where category_id is not null
)

select
    category_id,
    coalesce(category_name, 'Uncategorized') as category_name,
    description,
    created_at,
    updated_at,
    _loaded_at
from ranked
where rn = 1
  );