-- Cohort LTV: average lifetime net revenue per acquired customer,
-- by signup month and acquisition channel.
select
    signup_month as cohort_month,
    acquisition_channel,
    count(*) as acquired_customers,
    count(*) filter (where completed_orders > 0) as buying_customers,
    round(sum(lifetime_net_revenue_eur), 2) as cohort_net_revenue_eur,
    round({{ safe_divide('sum(lifetime_net_revenue_eur)', 'count(*)') }}, 2)
        as ltv_per_acquired_customer_eur,
    round({{ safe_divide('sum(lifetime_net_revenue_eur)',
                          'count(*) filter (where completed_orders > 0)') }}, 2)
        as ltv_per_buying_customer_eur,
    round({{ safe_divide('count(*) filter (where is_repeat_customer)',
                          'count(*) filter (where completed_orders > 0)') }}, 4)
        as repeat_purchase_rate
from {{ ref('dim_customers') }}
group by 1, 2
order by 1, 2
