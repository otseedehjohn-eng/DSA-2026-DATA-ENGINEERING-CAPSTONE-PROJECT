
  
    

  create  table "retail_dw"."analytics"."dim_payment_method__dbt_tmp"
  
  
    as
  
  (
    with methods as (
    select distinct payment_method
    from "retail_dw"."analytics"."stg_payments"
    where payment_method is not null

    union

    select 'unknown'::text as payment_method
)

select
    ('x' || substr(md5(payment_method), 1, 7))::bit(28)::int as payment_method_key,
    payment_method
from methods
  );
  