# Retail Data Warehouse – DSA 2026 Data Engineering Capstone

A dbt-based retail analytics warehouse project built on PostgreSQL. The project transforms retail shop data from raw staging tables into cleaned staging models and dimensional analytics models for reporting.

## Project Overview

The warehouse is organised around a dimensional model:

- **Staging layer:** cleans and standardises raw source records.
- **Marts layer:** creates customer, product, date and payment-method dimensions, plus an order-item fact table.
- **Data quality layer:** applies dbt schema tests and custom SQL assertions.

The dbt project is named `retail_dw` and uses the `retail_dw` dbt profile.

## Technology

- **PostgreSQL** – target data warehouse
- **dbt Core** – SQL-based transformation and modelling
- **SQL** – data cleaning, joins, dimensional modelling and calculations
- **CSV seed** – state-to-region reference data

## Data Sources

The dbt source configuration expects a PostgreSQL schema named `staging` containing these raw tables:

| Source table | Description |
|---|---|
| `categories` | Product categories |
| `customers` | Customer accounts |
| `addresses` | Customer billing and shipping addresses |
| `products` | Product catalogue |
| `orders` | Order headers |
| `order_items` | Individual product lines on orders |
| `payments` | Payment attempts associated with orders |

The source definitions refer to `_loaded_at` as the ingestion timestamp and configure freshness checks to warn after 24 hours and error after 72 hours.

**Important:** The uploaded project archive contains the dbt transformation project, but does not include the `src/main.py` ingestion program mentioned in the source YAML description. The raw `staging` tables must therefore be created and populated separately before running the dbt models.

## Warehouse Model

### Staging models

| dbt model | Purpose |
|---|---|
| `stg_categories` | Cleans category names and removes duplicate category records |
| `stg_customers` | Standardises customer names, email addresses and active status |
| `stg_addresses` | Normalises address fields and selects the latest record per address |
| `stg_products` | Cleans product details and prices |
| `stg_orders` | Standardises order dates, statuses and amounts |
| `stg_order_items` | Validates order-line identifiers and quantities; normalises discounts to the range 0–1 |
| `stg_payments` | Standardises payment methods and statuses |

Staging models are configured as **views**.

### Dimension and fact models

| dbt model | Type | Purpose |
|---|---|---|
| `dim_customer` | Dimension | Customer details enriched with a selected address and geographic region |
| `dim_product` | Dimension | Product details with category names |
| `dim_date` | Dimension | Calendar date attributes, including year, quarter, month and weekend flag |
| `dim_payment_method` | Dimension | Distinct payment methods, including an `unknown` member |
| `fact_order_items` | Fact | One row per order item, with customer, product, date and payment keys plus revenue, cost and profit |

The mart models are generally configured as **tables**. `fact_order_items.sql` explicitly configures an **incremental** materialisation using `order_item_id` as its unique key and `sync_all_columns` for schema changes.

### Fact table calculations

The order-item fact model calculates:

- `line_revenue` = quantity × unit price × (1 − discount percentage)
- `line_cost` = quantity × product cost price
- `line_profit` = line revenue − line cost

The model selects the latest successful payment method for an order where available; otherwise it uses `unknown`. Discount values supplied as either fractions (for example, `0.15`) or percentages (for example, `15`) are normalised to a fraction.

## Repository Structure

```text
DSA-2026-DATA-ENGINEERING-CAPSTONE-PROJECT-main/
├── dbt_project.yml
├── profiles.yml
├── profiles.yml.example
├── models/
│   ├── staging/
│   │   ├── _sources.yml
│   │   ├── _staging.yml
│   │   ├── stg_addresses.sql
│   │   ├── stg_categories.sql
│   │   ├── stg_customers.sql
│   │   ├── stg_order_items.sql
│   │   ├── stg_orders.sql
│   │   ├── stg_payments.sql
│   │   └── stg_products.sql
│   └── marts/
│       ├── _marts.yml
│       ├── dim_customer.sql
│       ├── dim_date.sql
│       ├── dim_payment_method.sql
│       ├── dim_product.sql
│       └── fact_order_items.sql
├── seeds/
│   └── state_region.csv
└── tests/
    ├── assert_line_profit_matches_formula.sql
    └── assert_positive_line_revenue.sql
```

Generated dbt artefacts such as `target/` and runtime logs are not required source files and are omitted from this overview.

## Prerequisites

1. A running PostgreSQL server.
2. A PostgreSQL database for the warehouse (the default configured database name is `retail_dw`).
3. Python and dbt Core with the PostgreSQL adapter (`dbt-postgres`) installed.
4. The seven raw source tables loaded into the PostgreSQL `staging` schema.
5. Access credentials for the PostgreSQL database.

Install dbt Core and its PostgreSQL adapter in your Python environment:

```bash
python -m pip install dbt-core dbt-postgres
```

## Configuration

The supplied `profiles.yml` configures a PostgreSQL connection for the `retail_dw` profile. It reads connection values from environment variables and uses the `analytics` schema for dbt output.

| Environment variable | Default |
|---|---|
| `WAREHOUSE_DB_HOST` | `localhost` |
| `WAREHOUSE_DB_PORT` | `5432` |
| `WAREHOUSE_DB_USER` | `postgres` |
| `WAREHOUSE_DB_PASSWORD` | empty string |
| `WAREHOUSE_DB_NAME` | `retail_dw` |

Set these variables to match your PostgreSQL setup. Do not commit real passwords or other secrets to GitHub.

For example, in **Windows PowerShell** for the current terminal session:

```powershell
$env:WAREHOUSE_DB_HOST = "localhost"
$env:WAREHOUSE_DB_PORT = "5432"
$env:WAREHOUSE_DB_USER = "postgres"
$env:WAREHOUSE_DB_PASSWORD = "your_password"
$env:WAREHOUSE_DB_NAME = "retail_dw"
```

The profile file must be available to dbt, normally at `~/.dbt/profiles.yml` (on Windows, typically `%USERPROFILE%\.dbt\profiles.yml`). Copy the project's profile configuration there if it is not already configured. The project also includes `profiles.yml.example` as a template; check the actual profile file and your local dbt setup before replacing an existing profile.

## Running the Project

Run these commands from the directory containing `dbt_project.yml`.

### 1. Check the connection

```bash
dbt debug
```

Resolve any connection or profile errors before proceeding.

### 2. Load the reference seed

```bash
dbt seed
```

This loads `seeds/state_region.csv`, which is used to map customer states to regions.

### 3. Check source freshness

```bash
dbt source freshness
```

This checks the `_loaded_at` timestamps against the freshness thresholds defined in `models/staging/_sources.yml`.

### 4. Build the warehouse

```bash
dbt build
```

`dbt build` runs the selected models and their configured tests. It requires the raw source tables to exist in the `staging` schema.

### 5. Run tests separately (optional)

```bash
dbt test
```

### 6. Generate and view documentation (optional)

```bash
dbt docs generate
dbt docs serve
```

Open the local address printed by dbt to browse the generated project documentation.

## Data Quality and Tests

The project defines dbt tests for source and model data, including:

- Not-null checks
- Uniqueness checks
- Accepted-value checks for selected status, region and Boolean fields
- Relationship checks between related staging and dimension models
- Source freshness checks

Two custom SQL tests are included:

1. **`assert_line_profit_matches_formula.sql`** – checks that line profit equals line revenue minus line cost, within a tolerance of 0.01.
2. **`assert_positive_line_revenue.sql`** – checks that fact rows do not have non-positive quantities, negative revenue, or discounts outside the 0–1 range.

Run `dbt test` or `dbt build` to execute the configured tests.

## Notes and Limitations

- The project expects the raw tables to be loaded into PostgreSQL schema `staging`; the archive does not include the ingestion script or raw source CSV files.
- The `state_region.csv` seed is used by `dim_customer` to derive a region from the customer's state.
- `dim_customer` and `dim_product` use generated row-number surrogate keys. These keys can change if the ordering or underlying source population changes; consider a persistent surrogate-key strategy if stable keys across rebuilds are a requirement.
- `fact_order_items` is incremental. For a full rebuild, use `dbt run --full-refresh` (or the corresponding full-refresh build workflow) after confirming that a rebuild is appropriate for your environment.
- Confirm the installed dbt version and adapter compatibility in your environment before deployment.

## Suggested Workflow

1. Provision the PostgreSQL database.
2. Load the source shop data into the seven required `staging` tables, including `_loaded_at`.
3. Configure and verify the dbt profile.
4. Load the state-region seed.
5. Run source freshness checks.
6. Build models and execute tests.
7. Inspect the dimension and fact tables in the `analytics` schema.
8. Connect a reporting or visualisation tool to the resulting warehouse tables, if required.

## Contribution

1. Create a feature branch.
2. Make changes to SQL models, YAML tests or project configuration.
3. Run `dbt build` and review the test results.
4. Submit a pull request describing the change.

## License

No license file was included in the supplied project archive. Add a `LICENSE` file if you intend to distribute this project publicly.
