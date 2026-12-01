/* @bruin
name: analytics.customer_daily_revenue
type: duckdb.sql
description: >-
  Daily customer order activity. In this course, recognized revenue means
  paid order amount and excludes pending or refunded orders.
owner: analytics@example.com
tags:
  - layer:mart
  - domain:commerce
meta:
  business_owner: finance@example.com
  metric_definition: >-
    Course metric: sum of order amount where normalized order status is paid.
  currency: Source currency; this version does not convert currencies.
  expected_update: daily
  known_limitation: >-
    Customer country uses the current customer record. This is not an
    accounting revenue-recognition policy.
depends:
  - analytics.fct_orders
  - analytics.dim_customers
materialization:
  type: table
  strategy: time_interval
  incremental_key: order_date
  time_granularity: date
columns:
  - name: customer_id
    type: string
    description: Customer identifier from the operational order system.
    primary_key: true
    checks:
      - name: not_null
  - name: order_date
    type: date
    description: Calendar date derived from the order timestamp.
    primary_key: true
    checks:
      - name: not_null
  - name: country
    type: string
    description: Current country from the customer dimension.
  - name: total_orders
    type: integer
    description: Count of all orders received for the customer and date.
  - name: paid_orders
    type: integer
    description: Count of orders whose normalized status is paid.
  - name: recognized_revenue
    type: decimal
    description: Paid order amount in the source currency.
    checks:
      - name: non_negative
  - name: refunded_amount
    type: decimal
    description: Order amount whose normalized status is refunded.
custom_checks:
  - name: unique_customer_day
    query: |
      SELECT customer_id, order_date
      FROM analytics.customer_daily_revenue
      GROUP BY customer_id, order_date
      HAVING COUNT(*) > 1
    count: 0
  - name: has_rows
    query: "SELECT COUNT(*) > 0 FROM analytics.customer_daily_revenue"
    value: 1
@bruin */

SELECT
  f.customer_id,
  f.order_date,
  c.country,
  COUNT(*) AS total_orders,
  SUM(CASE WHEN f.is_paid THEN 1 ELSE 0 END) AS paid_orders,
  SUM(f.recognized_revenue) AS recognized_revenue,
  SUM(
    CASE
      WHEN f.order_status = 'refunded' THEN f.order_amount
      ELSE CAST(0 AS DECIMAL(12, 2))
    END
  ) AS refunded_amount
FROM analytics.fct_orders f
LEFT JOIN analytics.dim_customers c
  ON f.customer_id = c.customer_id
  WHERE f.order_date BETWEEN CAST('{{ start_date }}' AS DATE)
  AND CAST('{{ end_date }}' AS DATE)
GROUP BY
  f.customer_id,
  f.order_date,
  c.country;

