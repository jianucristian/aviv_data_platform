CREATE OR REPLACE TASK raw.tsk_load_listings
  WAREHOUSE = 'COMPUTE_WH'
  SCHEDULE = '5 MINUTE'
AS
COPY INTO raw.listings
FROM ( 
    SELECT 
        $1::STRING,
        $2::STRING,
        $3::STRING,
        $4::STRING,
        $5::STRING,
        $6::STRING,
        $7::STRING,
        $8::STRING,
        CURRENT_TIMESTAMP()::STRING,
        METADATA$FILENAME::STRING,
        METADATA$FILE_ROW_NUMBER::STRING,
        METADATA$FILE_LAST_MODIFIED::STRING
    FROM @raw.inputs/listings.csv
    )
FILE_FORMAT = (TYPE = 'CSV' FIELD_DELIMITER = ',' SKIP_HEADER = 1);
ALTER TASK raw.tsk_load_listings RESUME;