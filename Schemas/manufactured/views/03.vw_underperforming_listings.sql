CREATE OR REPLACE VIEW manufactured.vw_underperforming_listings AS
SELECT
    property_type,
    region,
    leads_count,
    active_listings,
    CASE WHEN active_listings > 0 THEN leads_count / active_listings ELSE 0 END AS leads_per_active_listing
FROM manufactured.vw_leads_per_listing
WHERE leads_per_active_listing < 1
ORDER BY leads_per_active_listing ASC;
