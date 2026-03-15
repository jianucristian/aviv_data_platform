-- Mart model: fct_underperforming_listings
-- Property type / region combinations with < 1 lead per active listing.

select
    property_type,
    region,
    leads_count,
    active_listings,
    leads_per_active_listing
from {{ ref('fct_leads_per_listing') }}
where leads_per_active_listing < 1
order by leads_per_active_listing asc
