select
    session_id,
    customer_id,
    cast(session_date as date) as session_date,
    lower(channel) as channel,
    cast(added_to_cart as boolean) as added_to_cart,
    cast(started_checkout as boolean) as started_checkout,
    cast(purchased as boolean) as purchased
from {{ ref('raw_sessions') }}
