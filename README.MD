## Business change

Adds daily recognized revenue by customer and country.

## How the table is built

- One row: customer and order date
- Recognized revenue: paid order amount only
- Customer country: current value from the customer dimension
- Update method: replace the requested order-date range

## Evidence

- Pipeline validation passes
- January 2 rerun does not create duplicate rows
- C001 on January 1 matches 49.00 recognized revenue in the source

## First run and recovery

- Create a new time-interval table once with `--full-refresh`
- Run a narrow date window without `--full-refresh`
- Rebuild an affected date interval if source records change
