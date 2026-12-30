-- Which channels actually make money?
select channel, cac_eur, ltv_eur, ltv_to_cac_ratio, roas
from mart_channel_performance
order by ltv_to_cac_ratio desc;

-- Monthly trading KPIs
select month, net_revenue_eur, aov_eur, refund_rate, revenue_mom_growth
from mart_monthly_revenue
order by month;

-- Funnel conversion by channel
select channel,
       sum(sessions) as sessions,
       round(sum(purchased_sessions) * 1.0 / sum(sessions), 4) as conversion_rate
from mart_funnel_monthly
group by 1
order by conversion_rate desc;

-- Churn and MRR by plan, latest month
select plan, active_at_month_end, churn_rate, mrr_eur
from mart_subscription_churn
where month = (select max(month) from mart_subscription_churn);

-- Revenue at risk by RFM segment
select rfm_segment, count(*) as customers,
       round(sum(monetary_eur), 0) as lifetime_revenue_eur
from mart_rfm_segments
group by 1
order by lifetime_revenue_eur desc;
