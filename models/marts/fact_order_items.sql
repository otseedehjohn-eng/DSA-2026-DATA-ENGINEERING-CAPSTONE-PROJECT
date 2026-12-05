{{
    config(
        materialized='incremental',
        unique_key='order_item_id',
        on_schema_change='sync_all_columns'
    )
}}

with successful_payments as (
    select
        order_id,
        payment_method,
        updated_at,
        row_number() over (
            partition by order_id
            order by paid_at desc nulls last, updated_at desc nulls last, payment_id desc
        ) as rn
    from {{ ref('stg_payments') }}
    where payment_status in ('completed', 'success', 'succeeded', 'paid')
),

order_payment as (
    select
        order_id,
        payment_method,
        updated_at
    from successful_payments
    where rn = 1
),

source_lines as (
    select
        oi.order_item_id,
        oi.order_id,
        o.customer_id,
        dp.product_key,
        (o.order_date at time zone 'UTC')::date as order_date,
        o.order_status,
        coalesce(op.payment_method, 'unknown') as payment_method,
        oi.quantity,
        coalesce(oi.unit_price, dp.unit_price, 0.00::numeric(12, 2)) as unit_price,
        oi.discount_pct,
        dp.cost_price,
        greatest(
            oi.updated_at,
            o.updated_at,
            coalesce(op.updated_at, oi.updated_at)
        ) as effective_updated_at
    from {{ ref('stg_order_items') }} oi
    inner join {{ ref('stg_orders') }} o
        on oi.order_id = o.order_id
    inner join {{ ref('dim_product') }} dp
        on oi.product_id = dp.product_id
    left join order_payment op
        on o.order_id = op.order_id
    where o.order_date is not null
    {% if is_incremental() %}
      and greatest(
              oi.updated_at,
              o.updated_at,
              coalesce(op.updated_at, oi.updated_at)
          ) >= (
              select coalesce(max(updated_at), '1900-01-01'::timestamptz)
              from {{ this }}
          )
    {% endif %}
),

joined as (
    select
        sl.order_item_id,
        sl.order_id,
        dc.customer_key,
        sl.product_key,
        dd.order_date_key,
        dpm.payment_method_key,
        sl.order_status,
        sl.quantity,
        sl.unit_price,
        sl.discount_pct,
        round((sl.quantity * sl.unit_price * (1 - sl.discount_pct))::numeric, 2) as line_revenue,
        round((sl.quantity * sl.cost_price)::numeric, 2) as line_cost,
        sl.effective_updated_at as updated_at
    from source_lines sl
    inner join {{ ref('dim_customer') }} dc
        on sl.customer_id = dc.customer_id
    inner join {{ ref('dim_date') }} dd
        on sl.order_date = dd.full_date
    inner join {{ ref('dim_payment_method') }} dpm
        on sl.payment_method = dpm.payment_method
)

select
    order_item_id,
    order_id,
    customer_key,
    product_key,
    order_date_key,
    payment_method_key,
    order_status,
    quantity,
    unit_price,
    discount_pct,
    line_revenue,
    line_cost,
    round((line_revenue - line_cost)::numeric, 2) as line_profit,
    updated_at
from joined
