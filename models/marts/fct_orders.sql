{{
    config(
        materialized='incremental',
        unique_key='order_id',
        incremental_strategy='delete+insert'
    )
}}

-- Order fact table: one row per order, enriched with product economics.
-- Incremental on order_date so daily runs only process new orders.
-- Metric definitions:
--   gmv_eur          = list price * quantity (before discounts/refunds)
--   net_revenue_eur  = amount paid for completed orders, else 0
--   gross_margin_eur = net_revenue - product cost (completed orders only)

with orders as (
    select * from {{ ref('stg_orders') }}
    {% if is_incremental() %}
    where order_date > (select coalesce(max(order_date), '1900-01-01') from {{ this }})
    {% endif %}
),

products as (
    select * from {{ ref('stg_products') }}
)

select
    o.order_id,
    o.customer_id,
    o.product_id,
    p.product_name,
    p.category,
    o.order_date,
    date_trunc('month', o.order_date) as order_month,
    o.quantity,
    o.status,
    round(p.price_eur * o.quantity, 2) as gmv_eur,
    case when o.status = 'completed' then o.amount_eur else 0 end as net_revenue_eur,
    case when o.status = 'completed'
         then round(o.amount_eur - p.cost_eur * o.quantity, 2)
         else 0 end as gross_margin_eur,
    case when o.status = 'refunded' then o.amount_eur else 0 end as refunded_eur
from orders o
join products p on p.product_id = o.product_id
