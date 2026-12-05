
    
    

select
    payment_method_key as unique_field,
    count(*) as n_records

from "retail_dw"."analytics"."dim_payment_method"
where payment_method_key is not null
group by payment_method_key
having count(*) > 1


