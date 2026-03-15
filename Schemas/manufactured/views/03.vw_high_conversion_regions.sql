CREATE OR REPLACE VIEW manufactured.vw_high_conversion_regions AS
SELECT
    property_type,
    region,
    leads_count,
    active_listings,
    CASE WHEN active_listings > 0 THEN leads_count / active_listings ELSE 0 END AS leads_per_active_listing
FROM manufactured.vw_leads_per_listing
ORDER BY leads_per_active_listing DESC
LIMIT 10;
