-- Staging model: stg_listings
-- Equivalent of: raw.tsk_raw_to_stage_listings task transformation
-- Cleans, normalizes, and type-casts raw listing data for downstream consumption.

with source as (
    select * from {{ source('raw', 'listings') }}
),

cleaned as (
    select
        listing_id::int                    as listing_id,
        lower(property_type::string)       as property_type,
        lower(city::string)                as city,
        lower(region::string)              as region,
        price::decimal                     as price,
        created_at::timestamp_ntz          as created_at,
        updated_at::timestamp_ntz          as updated_at,
        agent_id::int                      as agent_id,
        create_date::timestamp_ntz         as create_date,
        file_name::string                  as file_name,
        file_row_number::int               as file_row_number,
        file_last_modified::timestamp_ntz  as file_last_modified
    from source
)

select * from cleaned
