/* @bruin
name: staging.stg_orders
type: duckdb.sql
depends:
  - raw.orders
materialization:
  type: table
  strategy: create+replace
  
columns:
  - name: order_id
    type: integer
    primary_key: true
    checks:
      - name: not_null
      - name: unique
  - name: customer_id
    type: string
    checks:
      - name: not_null
  - name: order_status
    type: string
    checks:
      - name: not_null
      - name: accepted_values
        value: ["paid", "pending", "refunded"]
  - name: order_amount
    type: decimal
    checks:
      - name: non_negative
@bruin */

SELECT
  CAST(order_id AS INTEGER) AS order_id,
  NULLIF(TRIM(customer_id), '') AS customer_id,
  CAST(order_ts AS TIMESTAMP) AS order_ts,
  CAST(order_ts AS DATE) AS order_date,
  LOWER(TRIM(status)) AS order_status,
  CAST(amount AS DECIMAL(12, 2)) AS order_amount
FROM raw.orders;

