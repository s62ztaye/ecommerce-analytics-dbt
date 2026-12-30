select
    product_id,
    product_name,
    lower(category) as category,
    {{ cents_to_euros('price_cents') }} as price_eur,
    {{ cents_to_euros('cost_cents') }} as cost_eur
from {{ ref('raw_products') }}
