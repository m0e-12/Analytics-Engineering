/* @bruin
name: analytics.fct_orders
type: duckdb.sql
depends:
  - staging.stg_orders
materialization:
  type: table
  strategy: create+replace
columns:
  - name: order_id
    type: integer
    primary_key: true
@bruin */

SELECT
  order_id,
  customer_id,
  order_ts,
  order_date,
  order_status,
  order_amount,
  order_status = 'paid' AS is_paid,
  CASE
    WHEN order_status = 'paid' THEN order_amount
    ELSE CAST(0 AS DECIMAL(12, 2))
  END AS recognized_revenue
FROM staging.stg_orders;
