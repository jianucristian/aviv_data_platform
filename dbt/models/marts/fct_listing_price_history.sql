-- Mart model: fct_listing_price_history
-- Full price history per listing with previous price and percent change.

select
    listing_id,
    property_type,
    region,
    price,
    created_at as valid_from,
    lead(created_at) over (partition by listing_id order by created_at) as valid_to,
    lag(price) over (partition by listing_id order by created_at) as prev_price,
    case
        when lag(price) over (partition by listing_id order by created_at) is null then null
        when lag(price) over (partition by listing_id order by created_at) = 0 then null
        else round(
            (price - lag(price) over (partition by listing_id order by created_at))
            / lag(price) over (partition by listing_id order by created_at) * 100, 2
        )
    end as percent_change_vs_prev
from {{ ref('stg_listings') }}
order by listing_id, valid_from
