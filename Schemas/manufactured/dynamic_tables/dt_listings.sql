CREATE OR ALTER DYNAMIC TABLE manufactured.dt_listings
  TARGET_LAG = '5 minutes'
  WAREHOUSE = COMPUTE_WH
  REFRESH_MODE = AUTO
  /* TODO: move this from auto-refresh into a process that handles last image of the record */
AS
    SELECT
        listing_id,
        property_type,
        city,
        region,
        price,
        created_at,
        updated_at,
        agent_id,
        create_date,
        file_name,
        file_row_number,
        file_last_modified
    FROM stage.listings
    QUALIFY ROW_NUMBER() OVER (PARTITION BY listing_id ORDER BY updated_at DESC) = 1;