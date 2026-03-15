CREATE OR REPLACE VIEW manufactured.vw_leads_per_listing AS    
    SELECT
        a.property_type,
        a.region,
        COUNT(l.contact_id) AS leads_count,
        COUNT(DISTINCT a.listing_id) AS active_listings
    FROM manufactured.vw_active_listings a
    LEFT JOIN stage.leads l ON a.listing_id = l.listing_id
    GROUP BY a.property_type, a.region