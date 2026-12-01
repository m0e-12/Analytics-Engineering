/* @bruin
name: staging.stg_customers
type: duckdb.sql
depends:
  - raw.customers
materialization:
  type: table
  strategy: create+replace
@bruin */

SELECT
  NULLIF(TRIM(customer_id), '') AS customer_id,
  TRIM(customer_name) AS customer_name,
  UPPER(TRIM(country)) AS country,
  CAST(created_date AS DATE) AS created_date
FROM raw.customers;
