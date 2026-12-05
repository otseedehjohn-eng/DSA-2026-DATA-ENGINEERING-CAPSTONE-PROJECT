-- Fails if line_profit deviates from line_revenue - line_cost.
select
    order_item_id,
    line_revenue,
    line_cost,
    line_profit
from "retail_dw"."analytics"."fact_order_items"
where abs(line_profit - round((line_revenue - line_cost)::numeric, 2)) > 0.01