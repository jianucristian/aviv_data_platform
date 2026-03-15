CREATE OR ALTER TASK raw.tsk_raw_to_stage_listings
WAREHOUSE = 'COMPUTE_WH'
AFTER raw.tsk_load_listings
AS
    INSERT INTO stage.listings (listing_id, property_type, city, region, price, created_at, updated_at, agent_id, create_date, file_name, file_row_number, file_last_modified)
    SELECT
        listing_id::INT,
        LOWER(property_type::STRING) AS property_type,
        LOWER(city::STRING) AS city,
        LOWER(region::STRING) AS region,
        price::DECIMAL,
        created_at::TIMESTAMP_NTZ,
        updated_at::TIMESTAMP_NTZ,
        agent_id::INT,
        create_date::TIMESTAMP_NTZ,
        file_name::STRING,
        file_row_number::INT,
        file_last_modified::TIMESTAMP_NTZ
    FROM raw.strm_listings
    WHERE METADATA$ACTION = 'INSERT';