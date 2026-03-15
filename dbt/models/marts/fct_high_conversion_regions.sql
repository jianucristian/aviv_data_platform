-- Mart model: fct_high_conversion_regions
-- Top regions ranked by leads per active listing.
-- LIMIT removed — filtering should happen at the BI/consumption layer.
-- If a fixed top-N is needed, materialize as table.

select
    property_type,
    region,
    leads_count,
    active_listings,
    leads_per_active_listing
from {{ ref('fct_leads_per_listing') }}
order by leads_per_active_listing desc
