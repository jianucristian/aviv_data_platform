-- Intermediate model: int_listings_deduplicated
-- Deduplicates staged listings to keep only the latest version per listing_id.
-- This is a building block for downstream marts, not a final business output.

{{
    config(
        materialized='table'
    )
}}

with ranked as (
    select
        listing_id,
        property_type,
        city,
        region,
        price,
        created_at,
        updated_at,
        agent_id,
        row_number() over (partition by listing_id order by updated_at desc) as rn
    from {{ ref('stg_listings') }}
)

select
    listing_id,
    property_type,
    city,
    region,
    price,
    created_at,
    updated_at,
    agent_id
from ranked
where rn = 1
