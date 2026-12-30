-- Cleaned customer dimension from the raw seed.
select
    customer_id,
    cast(signup_date as date) as signup_date,
    upper(country) as country,
    lower(acquisition_channel) as acquisition_channel,
    lower(segment) as segment,
    cast(updated_at as date) as updated_at
from {{ ref('raw_customers') }}
