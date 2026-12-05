
  
    

  create  table "retail_dw"."analytics"."dim_date__dbt_tmp"
  
  
    as
  
  (
    with date_bounds as (
    select
        least(
            coalesce(min((order_date at time zone 'UTC')::date), date '2020-01-01'),
            date '2020-01-01'
        ) as start_date,
        greatest(
            coalesce(max((order_date at time zone 'UTC')::date), current_date),
            current_date
        ) as end_date
    from "retail_dw"."analytics"."stg_orders"
),

spine as (
    select
        gs::date as full_date
    from date_bounds
    cross join lateral generate_series(start_date, end_date, interval '1 day') as gs
)

select
    to_char(full_date, 'YYYYMMDD')::int as order_date_key,
    full_date,
    extract(year from full_date)::int as year,
    extract(quarter from full_date)::int as quarter,
    extract(month from full_date)::int as month,
    trim(to_char(full_date, 'Month')) as month_name,
    extract(isodow from full_date)::int as day_of_week,
    (extract(isodow from full_date) in (6, 7)) as is_weekend
from spine
  );
  