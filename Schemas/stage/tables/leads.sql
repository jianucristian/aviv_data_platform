CREATE OR ALTER TABLE stage.leads (
    contact_id INT,
    listing_id INT,
    contact_source STRING,
    contact_timestamp TIMESTAMP_NTZ,
    create_date TIMESTAMP_NTZ,
    file_name STRING,
    file_row_number INT,
    file_last_modified TIMESTAMP_NTZ
);