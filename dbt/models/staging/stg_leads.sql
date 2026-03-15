-- Staging model: stg_leads
-- Equivalent of: raw.tsk_raw_to_stage_leads task transformation
-- Cleans and type-casts raw lead data for downstream consumption.

with source as (
    select * from {{ source('raw', 'leads') }}
),

cleaned as (
    select
        contact_id::int                    as contact_id,
        listing_id::int                    as listing_id,
        lower(contact_source)              as contact_source,
        contact_timestamp::timestamp_ntz   as contact_timestamp,
        create_date::timestamp_ntz         as create_date,
        file_name::string                  as file_name,
        file_row_number::int               as file_row_number,
        file_last_modified::timestamp_ntz  as file_last_modified
    from source
)

select * from cleaned
