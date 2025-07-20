{{
  config(
    materialized='table',
    alias='customers_dimension',
    cluster_by=['customer_id']
  )
}}

with customers as (
    select * from {{ ref('stg_customers') }}
),

customer_stats as (
    select
        customer_id,
        count(*) as total_orders,
        sum(total_amount) as lifetime_value,
        max(order_date) as last_order_date,
        min(order_date) as first_order_date
    from {{ ref('stg_orders') }}
    where order_status = 'COMPLETED'
    group by customer_id
),

final as (
    select
        c.customer_id,
        c.customer_name_clean as customer_name,
        c.email_clean as email,
        c.customer_status,
        c.created_at,
        c.updated_at,
        
        -- 注文統計
        coalesce(cs.total_orders, 0) as total_orders,
        coalesce(cs.lifetime_value, 0) as lifetime_value,
        cs.first_order_date,
        cs.last_order_date,
        
        -- 顧客セグメント
        case 
            when cs.lifetime_value >= 5000 then 'VIP'
            when cs.lifetime_value >= 1000 then 'HIGH_VALUE'
            when cs.lifetime_value >= 100 then 'REGULAR'
            when cs.lifetime_value > 0 then 'LOW_VALUE'
            else 'NEW'
        end as customer_segment,
        
        -- 活動ステータス
        case 
            when cs.last_order_date >= current_date - interval '30 days' then 'ACTIVE'
            when cs.last_order_date >= current_date - interval '90 days' then 'RECENT'
            when cs.last_order_date is not null then 'DORMANT'
            else 'NEVER_ORDERED'
        end as activity_status,
        
        current_timestamp as dbt_updated_at
        
    from customers c
    left join customer_stats cs
        on c.customer_id = cs.customer_id
)

select * from final