-- RFM segmentation as of the latest order date in the data.
--   recency_days = days since last completed order
--   frequency    = completed orders
--   monetary     = lifetime net revenue
-- Scores are quintiles (5 = best). Segment rules follow common CRM practice.
with base as (
    select
        customer_id,
        acquisition_channel,
        country,
        completed_orders as frequency,
        lifetime_net_revenue_eur as monetary_eur,
        datediff('day', last_order_date,
                 (select max(order_date) from {{ ref('fct_orders') }})) as recency_days
    from {{ ref('dim_customers') }}
    where completed_orders > 0
),

scored as (
    select
        *,
        6 - ntile(5) over (order by recency_days) as r_score,
        ntile(5) over (order by frequency) as f_score,
        ntile(5) over (order by monetary_eur) as m_score
    from base
)

select
    customer_id,
    acquisition_channel,
    country,
    recency_days,
    frequency,
    monetary_eur,
    r_score,
    f_score,
    m_score,
    case
        when r_score >= 4 and f_score >= 4 then 'Champions'
        when r_score >= 3 and f_score >= 3 then 'Loyal'
        when r_score >= 4 and f_score <= 2 then 'New / Promising'
        when r_score <= 2 and f_score >= 3 then 'At Risk'
        when r_score <= 2 and f_score <= 2 then 'Hibernating'
        else 'Needs Attention'
    end as rfm_segment
from scored
