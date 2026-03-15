CREATE OR ALTER TABLE stage.listings (
    listing_id INT,
    property_type STRING,
    city STRING,
    region STRING,
    price DECIMAL,
    created_at TIMESTAMP_NTZ,
    updated_at TIMESTAMP_NTZ,
    agent_id INT,
    create_date TIMESTAMP_NTZ,
    file_name STRING,
    file_row_number INT,
    file_last_modified TIMESTAMP_NTZ
);