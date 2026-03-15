-- Intermediate model: int_active_listings
-- Filters deduplicated listings to those updated within the last 7 days.
-- Used as a building block by multiple mart models.

select
    listing_id,
    property_type,
    region
from {{ ref('int_listings_deduplicated') }}
where updated_at >= dateadd(day, -7, current_date())
