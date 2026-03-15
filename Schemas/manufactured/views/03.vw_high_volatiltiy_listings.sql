CREATE OR REPLACE VIEW manufactured.vw_high_volatility_listings AS
SELECT
  listing_id,
  property_type,
  region,
  STDDEV(price) AS price_volatility,
  COUNT(DISTINCT price) AS price_change_count
FROM stage.listings
GROUP BY listing_id, property_type, region
HAVING price_change_count > 1
ORDER BY price_volatility DESC;