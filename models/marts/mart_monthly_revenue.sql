-- Monthly trading KPIs.
--   AOV             = net revenue / completed orders
--   refund_rate     = refunded orders / all orders
--   margin_rate     = gross margin / net revenue
--   revenue_growth  = month-over-month net revenue growth
with monthly as (
    select
        order_month as month,
        count(*) as total_orders,
        count(*) filter (where status = 'completed') as completed_orders,
        count(*) filter (where status = 'refunded') as refunded_orders,
        count(distinct customer_id) filter (where status = 'completed') as buying_customers,
        sum(gmv_eur) filter (where status = 'completed') as gmv_eur,
        sum(net_revenue_eur) as net_revenue_eur,
        sum(gross_margin_eur) as gross_margin_eur,
        sum(refunded_eur) as refunded_eur
    from {{ ref('fct_orders') }}
    group by 1
)

select
    month,
    total_orders,
    completed_orders,
    buying_customers,
    round(gmv_eur, 2) as gmv_eur,
    round(net_revenue_eur, 2) as net_revenue_eur,
    round(gross_margin_eur, 2) as gross_margin_eur,
    round(refunded_eur, 2) as refunded_eur,
    round({{ safe_divide('net_revenue_eur', 'completed_orders') }}, 2) as aov_eur,
    round({{ safe_divide('refunded_orders', 'total_orders') }}, 4) as refund_rate,
    round({{ safe_divide('gross_margin_eur', 'net_revenue_eur') }}, 4) as gross_margin_rate,
    round({{ safe_divide(
        'net_revenue_eur - lag(net_revenue_eur) over (order by month)',
        'lag(net_revenue_eur) over (order by month)') }}, 4) as revenue_mom_growth
from monthly
order by month
