-- Customer dimension with lifetime behaviour.
--   lifetime_net_revenue_eur = sum of completed-order revenue
--   repeat_customer          = 2+ completed orders
with customers as (
    select * from {{ ref('stg_customers') }}
),

order_agg as (
    select
        customer_id,
        count(*) filter (where status = 'completed') as completed_orders,
        count(*) filter (where status = 'refunded') as refunded_orders,
        sum(net_revenue_eur) as lifetime_net_revenue_eur,
        sum(gross_margin_eur) as lifetime_gross_margin_eur,
        min(order_date) filter (where status = 'completed') as first_order_date,
        max(order_date) filter (where status = 'completed') as last_order_date
    from {{ ref('fct_orders') }}
    group by 1
),

subs as (
    select
        customer_id,
        bool_or(status = 'active') as has_active_subscription,
        max(plan) as latest_plan
    from {{ ref('stg_subscriptions') }}
    group by 1
)

select
    c.customer_id,
    c.signup_date,
    date_trunc('month', c.signup_date) as signup_month,
    c.country,
    c.acquisition_channel,
    c.segment,
    coalesce(o.completed_orders, 0) as completed_orders,
    coalesce(o.refunded_orders, 0) as refunded_orders,
    coalesce(o.lifetime_net_revenue_eur, 0) as lifetime_net_revenue_eur,
    coalesce(o.lifetime_gross_margin_eur, 0) as lifetime_gross_margin_eur,
    o.first_order_date,
    o.last_order_date,
    coalesce(o.completed_orders, 0) >= 2 as is_repeat_customer,
    coalesce(s.has_active_subscription, false) as has_active_subscription,
    s.latest_plan
from customers c
left join order_agg o on o.customer_id = c.customer_id
left join subs s on s.customer_id = c.customer_id
