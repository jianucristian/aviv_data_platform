CREATE OR REPLACE VIEW manufactured.vw_active_listings AS
    SELECT 
        listing_id,
        property_type,
        region
    FROM manufactured.dt_listings
    WHERE updated_at >= DATEADD(day, -7, CURRENT_DATE());