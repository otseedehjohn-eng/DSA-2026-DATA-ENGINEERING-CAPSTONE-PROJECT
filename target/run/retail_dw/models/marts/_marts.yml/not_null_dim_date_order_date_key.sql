
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select order_date_key
from "retail_dw"."analytics"."dim_date"
where order_date_key is null



  
  
      
    ) dbt_internal_test