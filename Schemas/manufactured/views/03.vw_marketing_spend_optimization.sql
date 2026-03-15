CREATE OR REPLACE VIEW manufactured.vw_marketing_spend_optimization AS
SELECT
    l.property_type,
    l.region,
    COUNT(CASE WHEN s.contact_source = 'paid' THEN 1 END) AS paid_leads,
    COUNT(CASE WHEN s.contact_source = 'organic' THEN 1 END) AS organic_leads
FROM stage.leads s
JOIN manufactured.vw_active_listings l ON s.listing_id = l.listing_id
GROUP BY l.property_type, l.region
ORDER BY paid_leads DESC;
