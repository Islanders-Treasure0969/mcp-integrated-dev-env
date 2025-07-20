{{
  config(
    materialized='table',
    alias='orders_fact',
    cluster_by=['order_date', 'customer_id']
  )
}}

with orders as (
    select * from {{ ref('stg_orders') }}
),

customers as (
    select 
        customer_id,
        customer_segment,
        activity_status
    from {{ ref('dim_customers') }}
),

final as (
    select
        o.order_id,
        o.customer_id,
        o.order_date,
        o.total_amount,
        o.order_status,
        o.order_value_tier,
        o.order_month,
        o.order_year,
        o.order_quarter,
        
        -- 顧客情報の結合
        c.customer_segment,
        c.activity_status,
        
        -- 派生メトリクス
        case 
            when o.order_status = 'COMPLETED' then o.total_amount
            else 0
        end as completed_amount,
        
        case 
            when o.order_status = 'COMPLETED' then 1
            else 0
        end as completed_order_flag,
        
        -- 時系列分析用
        lag(o.order_date) over (
            partition by o.customer_id 
            order by o.order_date
        ) as previous_order_date,
        
        row_number() over (
            partition by o.customer_id 
            order by o.order_date
        ) as customer_order_sequence,
        
        current_timestamp as dbt_updated_at
        
    from orders o
    left join customers c
        on o.customer_id = c.customer_id
)

select * from final