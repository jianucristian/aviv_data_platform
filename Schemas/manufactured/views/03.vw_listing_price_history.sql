CREATE OR REPLACE VIEW manufactured.vw_listing_price_history AS
SELECT
  listing_id,
  property_type,
  region,
  price,
  created_at AS valid_from,
  LEAD(created_at) OVER (PARTITION BY listing_id ORDER BY created_at) AS valid_to,
  LAG(price) OVER (PARTITION BY listing_id ORDER BY created_at) AS prev_price,
  CASE
    WHEN LAG(price) OVER (PARTITION BY listing_id ORDER BY created_at) IS NULL THEN NULL
    WHEN LAG(price) OVER (PARTITION BY listing_id ORDER BY created_at) = 0 THEN NULL
    ELSE ROUND(
      (price - LAG(price) OVER (PARTITION BY listing_id ORDER BY created_at)) 
      / LAG(price) OVER (PARTITION BY listing_id ORDER BY created_at) * 100, 2)
  END AS percent_change_vs_prev
FROM stage.listings
ORDER BY listing_id, valid_from;