-- Acquisition-channel economics.
--   CAC       = total channel spend / customers acquired via the channel
--   LTV       = average lifetime net revenue per acquired customer
--   LTV:CAC   = LTV / CAC  (rule of thumb: healthy above ~3)
--   ROAS      = lifetime net revenue of acquired customers / channel spend
with spend as (
    select channel, sum(spend_eur) as total_spend_eur
    from {{ ref('stg_marketing_spend') }}
    group by 1
),

customers as (
    select
        acquisition_channel as channel,
        count(*) as acquired_customers,
        count(*) filter (where completed_orders > 0) as buying_customers,
        count(*) filter (where is_repeat_customer) as repeat_customers,
        sum(lifetime_net_revenue_eur) as lifetime_net_revenue_eur,
        sum(lifetime_gross_margin_eur) as lifetime_gross_margin_eur
    from {{ ref('dim_customers') }}
    group by 1
)

select
    c.channel,
    c.acquired_customers,
    c.buying_customers,
    round(s.total_spend_eur, 2) as total_spend_eur,
    round(c.lifetime_net_revenue_eur, 2) as lifetime_net_revenue_eur,
    round({{ safe_divide('s.total_spend_eur', 'c.acquired_customers') }}, 2) as cac_eur,
    round({{ safe_divide('c.lifetime_net_revenue_eur', 'c.acquired_customers') }}, 2) as ltv_eur,
    -- LTV:CAC simplifies to lifetime revenue / spend (customers cancel out)
    round({{ safe_divide('c.lifetime_net_revenue_eur', 's.total_spend_eur') }}, 2) as ltv_to_cac_ratio,
    round({{ safe_divide('c.lifetime_net_revenue_eur', 's.total_spend_eur') }}, 2) as roas,
    round({{ safe_divide('c.repeat_customers', 'c.buying_customers') }}, 4) as repeat_purchase_rate,
    round({{ safe_divide('c.buying_customers', 'c.acquired_customers') }}, 4) as signup_to_buyer_rate
from customers c
join spend s on s.channel = c.channel
order by ltv_to_cac_ratio desc
