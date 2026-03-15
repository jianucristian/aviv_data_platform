CREATE OR REPLACE TASK raw.tsk_raw_to_stage_leads
WAREHOUSE = 'COMPUTE_WH'
AFTER raw.tsk_load_leads
AS
    INSERT INTO stage.leads (contact_id, listing_id, contact_source, contact_timestamp, create_date, file_name, file_row_number, file_last_modified)
    SELECT
        contact_id::INT,
        listing_id::INT,
        LOWER(contact_source) AS contact_source,
        contact_timestamp::TIMESTAMP_NTZ,
        create_date::TIMESTAMP_NTZ,
        file_name::STRING,
        file_row_number::INT,
        file_last_modified::TIMESTAMP_NTZ
    FROM raw.strm_leads
    WHERE METADATA$ACTION = 'INSERT';