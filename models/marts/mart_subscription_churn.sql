-- Monthly subscription KPIs by plan.
--   active_at_month_end = subscriptions started and not yet churned
--   churn_rate          = churned in month / active at previous month end
--   MRR                 = active subscriptions * monthly plan price
with months as (
    select distinct date_trunc('month', month) as month
    from {{ ref('stg_marketing_spend') }}
),

plans as (
    select distinct plan, monthly_price_eur from {{ ref('stg_subscriptions') }}
),

grid as (
    select m.month, p.plan, p.monthly_price_eur
    from months m cross join plans p
),

agg as (
    select
        g.month,
        g.plan,
        g.monthly_price_eur,
        count(s.subscription_id) filter (
            where s.started_on < g.month + interval 1 month
              and (s.churned_on is null or s.churned_on >= g.month + interval 1 month)
        ) as active_at_month_end,
        count(s.subscription_id) filter (
            where date_trunc('month', s.started_on) = g.month
        ) as new_subscriptions,
        count(s.subscription_id) filter (
            where date_trunc('month', s.churned_on) = g.month
        ) as churned_subscriptions
    from grid g
    left join {{ ref('stg_subscriptions') }} s on s.plan = g.plan
    group by 1, 2, 3
)

select
    month,
    plan,
    active_at_month_end,
    new_subscriptions,
    churned_subscriptions,
    round(active_at_month_end * monthly_price_eur, 2) as mrr_eur,
    round({{ safe_divide('churned_subscriptions',
        'lag(active_at_month_end) over (partition by plan order by month)') }}, 4) as churn_rate
from agg
order by month, plan
