-- Monthly conversion funnel: sessions -> add to cart -> checkout -> purchase.
--   conversion_rate     = purchased sessions / all sessions
--   cart_rate           = add-to-cart sessions / all sessions
--   checkout_rate       = checkout sessions / add-to-cart sessions
--   purchase_rate       = purchased / checkout sessions
select
    date_trunc('month', session_date) as month,
    channel,
    count(*) as sessions,
    count(*) filter (where added_to_cart) as add_to_cart_sessions,
    count(*) filter (where started_checkout) as checkout_sessions,
    count(*) filter (where purchased) as purchased_sessions,
    round({{ safe_divide('count(*) filter (where purchased)', 'count(*)') }}, 4) as conversion_rate,
    round({{ safe_divide('count(*) filter (where added_to_cart)', 'count(*)') }}, 4) as cart_rate,
    round({{ safe_divide('count(*) filter (where started_checkout)',
                          'count(*) filter (where added_to_cart)') }}, 4) as checkout_rate,
    round({{ safe_divide('count(*) filter (where purchased)',
                          'count(*) filter (where started_checkout)') }}, 4) as purchase_rate
from {{ ref('stg_sessions') }}
group by 1, 2
order by 1, 2
