
  
    

  create  table "retail_dw"."analytics"."dim_product__dbt_tmp"
  
  
    as
  
  (
    select
    row_number() over (order by p.product_id)::int as product_key,
    p.product_id,
    p.sku,
    p.product_name,
    coalesce(c.category_name, 'Uncategorized') as category_name,
    p.unit_price,
    p.cost_price,
    p.is_active
from "retail_dw"."analytics"."stg_products" p
left join "retail_dw"."analytics"."stg_categories" c
    on p.category_id = c.category_id
  );
  