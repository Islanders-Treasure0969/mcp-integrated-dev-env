{{
  config(
    materialized='view',
    alias='staging_orders'
  )
}}

with source_data as (
    select
        order_id,
        customer_id,
        order_date,
        total_amount,
        status
    from {{ source('raw_data', 'orders') }}
),

cleaned_data as (
    select
        order_id,
        customer_id,
        order_date,
        total_amount,
        upper(trim(status)) as order_status,
        -- 注文額のカテゴリ分け
        case 
            when total_amount >= 1000 then 'HIGH'
            when total_amount >= 100 then 'MEDIUM'
            else 'LOW'
        end as order_value_tier,
        -- 年月の抽出
        date_trunc('month', order_date) as order_month,
        extract(year from order_date) as order_year,
        extract(quarter from order_date) as order_quarter
    from source_data
    where order_date is not null
      and total_amount > 0
)

select * from cleaned_data