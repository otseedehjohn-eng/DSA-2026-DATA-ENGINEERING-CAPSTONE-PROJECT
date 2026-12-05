
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select payment_method_key
from "retail_dw"."analytics"."fact_order_items"
where payment_method_key is null



  
  
      
    ) dbt_internal_test