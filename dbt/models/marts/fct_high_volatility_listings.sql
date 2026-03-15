-- Mart model: fct_high_volatility_listings
-- Listings with more than one distinct price point, ranked by price volatility.

select
    listing_id,
    property_type,
    region,
    stddev(price)            as price_volatility,
    count(distinct price)    as price_change_count
from {{ ref('stg_listings') }}
group by listing_id, property_type, region
having price_change_count > 1
order by price_volatility desc
