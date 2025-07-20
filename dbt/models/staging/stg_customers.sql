{{
  config(
    materialized='view',
    alias='staging_customers'
  )
}}

with source_data as (
    select
        customer_id,
        customer_name,
        email,
        created_at,
        updated_at
    from {{ source('raw_data', 'customers') }}
),

cleaned_data as (
    select
        customer_id,
        trim(upper(customer_name)) as customer_name_clean,
        lower(trim(email)) as email_clean,
        created_at,
        updated_at,
        -- 顧客のティア計算
        case 
            when customer_id is not null then 'ACTIVE'
            else 'INACTIVE'
        end as customer_status
    from source_data
)

select * from cleaned_data