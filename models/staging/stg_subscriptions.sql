select
    subscription_id,
    customer_id,
    lower(plan) as plan,
    {{ cents_to_euros('monthly_price_cents') }} as monthly_price_eur,
    cast(started_on as date) as started_on,
    try_cast(nullif(cast(churned_on as varchar), '') as date) as churned_on,
    lower(status) as status
from {{ ref('raw_subscriptions') }}
