/* @bruin
name: analytics.dim_customers
type: duckdb.sql
depends:
  - staging.stg_customers
materialization:
  type: table
  strategy: create+replace
columns:
  - name: customer_id
    type: string
    primary_key: true
    checks:
      - name: not_null
      - name: unique
@bruin */

SELECT
  customer_id,
  customer_name,
  country,
  created_date
FROM staging.stg_customers;
