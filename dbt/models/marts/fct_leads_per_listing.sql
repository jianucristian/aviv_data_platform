-- Mart model: fct_leads_per_listing
-- Key business metric: leads per active listing by property type and region.
-- Computes the ratio once; downstream models filter/sort this result.

select
    a.property_type,
    a.region,
    count(l.contact_id)          as leads_count,
    count(distinct a.listing_id) as active_listings,
    case
        when count(distinct a.listing_id) > 0
        then count(l.contact_id) / count(distinct a.listing_id)
        else 0
    end as leads_per_active_listing
from {{ ref('int_active_listings') }} a
left join {{ ref('stg_leads') }} l
    on a.listing_id = l.listing_id
group by a.property_type, a.region
