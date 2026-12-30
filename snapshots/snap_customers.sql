{% snapshot snap_customers %}
{{
    config(
        target_schema='snapshots',
        unique_key='customer_id',
        strategy='check',
        check_cols=['segment', 'country', 'acquisition_channel']
    )
}}
-- Slowly-changing customer attributes: keeps history when a customer's
-- segment or country changes, so past reports stay reproducible.
select * from {{ ref('stg_customers') }}
{% endsnapshot %}
