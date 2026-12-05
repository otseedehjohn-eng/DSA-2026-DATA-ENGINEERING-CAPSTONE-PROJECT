
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  -- Fails if any fact row has non-positive quantity or negative line revenue.
select
    order_item_id,
    quantity,
    unit_price,
    discount_pct,
    line_revenue
from "retail_dw"."analytics"."fact_order_items"
where quantity <= 0
   or line_revenue < 0
   or discount_pct < 0
   or discount_pct > 1
  
  
      
    ) dbt_internal_test