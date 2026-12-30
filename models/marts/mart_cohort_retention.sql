-- Signup-cohort retention: share of each monthly cohort that placed a
-- completed order in each subsequent month (month_number 0 = signup month).
with cohorts as (
    select customer_id, signup_month from {{ ref('dim_customers') }}
),

activity as (
    select distinct customer_id, order_month
    from {{ ref('fct_orders') }}
    where status = 'completed'
),

cohort_size as (
    select signup_month, count(*) as cohort_customers
    from cohorts group by 1
)

select
    c.signup_month as cohort_month,
    datediff('month', c.signup_month, a.order_month) as month_number,
    cs.cohort_customers,
    count(distinct a.customer_id) as active_customers,
    round({{ safe_divide('count(distinct a.customer_id)', 'cs.cohort_customers') }}, 4)
        as retention_rate
from cohorts c
join activity a on a.customer_id = c.customer_id
join cohort_size cs on cs.signup_month = c.signup_month
where a.order_month >= c.signup_month
group by 1, 2, 3
order by 1, 2
