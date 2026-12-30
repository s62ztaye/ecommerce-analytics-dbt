-- One row per order. Amounts converted from cents to euros here so every
-- downstream model works in a single, explicit unit.
select
    order_id,
    customer_id,
    product_id,
    cast(order_date as date) as order_date,
    quantity,
    {{ cents_to_euros('amount_cents') }} as amount_eur,
    lower(status) as status
from {{ ref('raw_orders') }}
