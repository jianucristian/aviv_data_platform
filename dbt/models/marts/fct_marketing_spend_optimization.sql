-- Mart model: fct_marketing_spend_optimization
-- Paid vs organic lead volumes per property type and region for active listings.

select
    l.property_type,
    l.region,
    count(case when s.contact_source = 'paid' then 1 end)    as paid_leads,
    count(case when s.contact_source = 'organic' then 1 end) as organic_leads
from {{ ref('stg_leads') }} s
join {{ ref('int_active_listings') }} l
    on s.listing_id = l.listing_id
group by l.property_type, l.region
order by paid_leads desc
