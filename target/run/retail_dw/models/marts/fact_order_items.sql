
      
        
        
        delete from "retail_dw"."analytics"."fact_order_items" as DBT_INTERNAL_DEST
        where (order_item_id) in (
            select distinct order_item_id
            from "fact_order_items__dbt_tmp042406924303" as DBT_INTERNAL_SOURCE
        );

    

    insert into "retail_dw"."analytics"."fact_order_items" ("order_item_id", "order_id", "customer_key", "product_key", "order_date_key", "payment_method_key", "order_status", "quantity", "unit_price", "discount_pct", "line_revenue", "line_cost", "line_profit", "updated_at")
    (
        select "order_item_id", "order_id", "customer_key", "product_key", "order_date_key", "payment_method_key", "order_status", "quantity", "unit_price", "discount_pct", "line_revenue", "line_cost", "line_profit", "updated_at"
        from "fact_order_items__dbt_tmp042406924303"
    )
  