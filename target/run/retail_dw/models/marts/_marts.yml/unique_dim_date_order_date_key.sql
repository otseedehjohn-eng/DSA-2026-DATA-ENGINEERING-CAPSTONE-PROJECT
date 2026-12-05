
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

select
    order_date_key as unique_field,
    count(*) as n_records

from "retail_dw"."analytics"."dim_date"
where order_date_key is not null
group by order_date_key
having count(*) > 1



  
  
      
    ) dbt_internal_test