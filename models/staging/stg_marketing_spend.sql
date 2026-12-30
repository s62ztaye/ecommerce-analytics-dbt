select
    cast(month as date) as month,
    lower(channel) as channel,
    {{ cents_to_euros('spend_cents') }} as spend_eur
from {{ ref('raw_marketing_spend') }}
