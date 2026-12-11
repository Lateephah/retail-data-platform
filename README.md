# Online Retail Data Platform

## Project Overview

The Online Retail Data Platform is an end-to-end data engineering project designed to extract, load, transform, and analyze retail transactional data.

The project uses Python to extract data from a PostgreSQL source database and load it into a local PostgreSQL data warehouse. dbt (Data Build Tool) is then used to transform the raw data into structured staging models and analytical data marts based on a dimensional model.

The resulting warehouse supports business analysis, including sales performance, product performance, customer spending patterns, order status, and payment trends.

## Project Objectives

- Build an automated data extraction and loading pipeline using Python.
- Load source data into a PostgreSQL data warehouse.
- Implement incremental data loading using timestamps and watermarks.
- Use dbt to transform raw data into analytical models.
- Design a dimensional model using fact and dimension tables.
- Implement data quality tests to improve data reliability.
- Write SQL queries to generate meaningful business insights.

## Technology Stack

| Technology   | Purpose                                |
| ------------ | -------------------------------------- |
| Python       | Data extraction and loading            |
| Pandas       | Data manipulation and chunk processing |
| SQLAlchemy   | Database connectivity                  |
| PostgreSQL   | Source database and data warehouse     |
| dbt          | Data transformation and testing        |
| pgAdmin 4    | Database management and SQL execution  |
| Git & GitHub | Version control and collaboration      |

## Data Architecture

The project follows a structured ELT-style workflow:

1. **Source:** Retail transactional data is stored in a PostgreSQL database.
2. **Extraction:** Python extracts records from the source tables.
3. **Loading:** Extracted data is loaded into the local PostgreSQL warehouse under the `staging` schema.
4. **Transformation:** dbt transforms the staged data into clean, structured models.
5. **Data Marts:** dbt builds dimension and fact tables in the `dbt_dev` schema.
6. **Analysis:** SQL queries are used to analyse business performance and generate insights.

### Architecture Flow

```text
PostgreSQL Source Database
          |
          v
   Python Extraction
          |
          v
   Python Data Loading
          |
          v
PostgreSQL Data Warehouse
      (staging schema)
          |
          v
     dbt Transformations
          |
          v
   dbt Staging Models
          |
          v
    dbt Data Marts
      (dbt_dev schema)
          |
          v
   Business Analysis
      (SQL Queries)
```

## Source Data

The source database contains seven retail tables:

| Source Table | Description                       |
| ------------ | --------------------------------- |
| categories   | Product category information      |
| customers    | Customer information              |
| addresses    | Customer address records          |
| products     | Product details and pricing       |
| orders       | Customer order transactions       |
| order_items  | Individual products within orders |
| payments     | Payment transaction records       |

### Source Data Volume

| Table       | Number of Records |
| ----------- | ----------------: |
| categories  |                 8 |
| customers   |               310 |
| addresses   |               465 |
| products    |                48 |
| orders      |             1,500 |
| order_items |             3,651 |
| payments    |             1,583 |
| **Total**   |         **7,565** |

## Data Pipeline Implementation

### 1. Data Extraction and Loading

Python is used to extract data from the source PostgreSQL database using Pandas and SQLAlchemy.

Data is extracted in chunks and loaded into the local PostgreSQL warehouse under the `staging` schema.

### 2. Incremental Loading

An incremental loading process was implemented to identify and load records using their `updated_at` timestamps.

A watermark table, `staging.etl_watermarks`, tracks the last successful processing timestamp and the number of rows loaded for each source table.

The pipeline also uses upsert operations to handle existing records and avoid duplicate primary keys.

### 3. Data Transformation with dbt

dbt is used to transform the staged source tables into analytical models.

**Staging models:**

- stg_customers
- stg_categories
- stg_addresses
- stg_products
- stg_orders
- stg_order_items
- stg_payments

**Dimension tables:**

- dim_customers
- dim_categories
- dim_products
- dim_addresses
- dim_dates

**Fact tables:**

- fact_orders
- fact_order_items
- fact_payments

## Data Warehouse Design

The analytical data warehouse follows a star-schema approach.

### Dimension Tables

Dimension tables provide descriptive information used to analyse business transactions.

| Dimension      | Purpose                      |
| -------------- | ---------------------------- |
| dim_customers  | Customer details             |
| dim_categories | Product category details     |
| dim_products   | Product information          |
| dim_addresses  | Customer address information |
| dim_dates      | Calendar and date attributes |

### Fact Tables

Fact tables store measurable business transactions.

| Fact Table       | Grain                           |
| ---------------- | ------------------------------- |
| fact_orders      | One row per order               |
| fact_order_items | One row per order item          |
| fact_payments    | One row per payment transaction |

The three fact tables support different analytical needs: order-level performance, product-level sales, and payment-level activity.

## Data Quality and Testing

Data quality checks are implemented using dbt tests.

Tests include:

- Primary key uniqueness.
- Not-null constraints.
- Referential integrity between related models.
- Relationships between fact tables and dimension tables.

The staging models passed 21 dbt data quality tests during validation.

## Business Analysis

Seven SQL business analysis queries were developed to explore the retail data.

The analysis covers:

1. Overall business performance.
2. Monthly sales performance.
3. Top 10 products by net sales.
4. Sales performance by product category.
5. Top 10 customers by spending.
6. Order status distribution.
7. Payment methods and payment status analysis.

### Key Business Findings

| Metric                      |          Result |
| --------------------------- | --------------: |
| Total orders                |           1,500 |
| Total order value           |      72,551,825 |
| Average order value         |       48,367.88 |
| Top product by net sales    |     Smart Watch |
| Top product net sales       |       4,922,750 |
| Highest-performing category |  Home & Kitchen |
| Category net sales          |      14,468,250 |
| Highest-spending customer   | Customer ID 116 |
| Customer spending           |         760,575 |

October recorded the highest monthly net sales at 10,505,940.

These findings demonstrate how the data warehouse can support business decisions involving sales trends, product performance, customer value, and payment activity.



### Business Analysis Results

The following screenshots provide visual evidence of the SQL-based business analysis performed using the analytical data warehouse.

#### 1. Overall Business Performance

![Overall Business Performance](screenshots/overall_business_performance.png)

Provides an overview of total orders, total order value, and average order value.

#### 2. Monthly Sales Performance

![Monthly Sales Performance](screenshots/monthly_sales_performance.png)

Shows monthly sales trends, including order volume, units sold, gross sales, discounts, and net sales.

#### 3. Sales Performance by Product Category

![Sales by Product Category](screenshots/sales_by_product_cat.png)

Highlights category-level performance based on units sold, gross sales, discounts, and net sales.

#### 4. Top 10 Customers by Spending

![Top 10 Customers by Spending](screenshots/10_customers_by_spending.png)

Identifies the highest-spending customers and compares their order activity and total spending.

#### 5. Order Status Analysis

![Order Status Analysis](screenshots/order_status_analysis.png)

Examines the distribution of orders across different statuses and their associated order values.

#### 6. Payment Status Analysis

![Payment Status Analysis](screenshots/payment_status_analysis.png)

Analyses payment methods, transaction statuses, transaction volumes, and payment amounts.


## Project Structure

```text
retail-data-platform/
│
├── docs/
│   ├── warehouse_erd.md
│   └── data_quality.md
│
├── sql/
│   ├── warehouse_ddl.sql
│   ├── load_dimensions.sql
│   ├── load_facts.sql
│   └── analysis_queries.sql
│
├── src/
│   ├── __init__.py
│   ├── config.py
│   ├── db.py
│   ├── extract.py
│   ├── load.py
│   ├── incremental.py
│   └── main.py
│
├── dbt_project/
│   ├── dbt_project.yml
│   ├── models/
│   │   ├── staging/
│   │   └── marts/
│   └── tests/
│
├── tests/
├── .env.example
├── .gitignore
├── requirements.txt
└── README.md
```

## Setup and Execution

### Prerequisites

- Python 3.x
- PostgreSQL
- pgAdmin 4
- Git
- dbt with the PostgreSQL adapter

### 1. Clone the Repository

```bash
git clone https://github.com/Lateephah/retail-data-platform.git

cd retail-data-platform
```

### 2. Create and Activate a Virtual Environment

```powershell
python -m venv .venv

.venv\Scripts\Activate.ps1
```

### 3. Install Dependencies

```bash
pip install -r requirements.txt
```

### 4. Configure Environment Variables

Create a `.env` file in the project root using the variable names provided in `.env.example`.

Add the appropriate source database and local warehouse connection details.

**Never commit `.env` or expose database credentials in the repository.**

### 5. Run the Initial Extraction and Loading Pipeline

```bash
python -m src.main
```

### 6. Run the Incremental Pipeline

```bash
python -m src.incremental
```

### 7. Run dbt Transformations

```powershell
dbt debug --project-dir dbt_project --profiles-dir "$env:USERPROFILE\.dbt"
```

```powershell
dbt run --project-dir dbt_project --profiles-dir "$env:USERPROFILE\.dbt"
```

### 8. Run dbt Tests

```powershell
dbt test --project-dir dbt_project --profiles-dir "$env:USERPROFILE\.dbt"
```

### 9. Execute Business Analysis Queries

Open `sql/analysis_queries.sql` in pgAdmin 4 and execute the queries against the analytical models in the `dbt_dev` schema.

## Future Improvements

Potential enhancements include:

- Implementing more robust incremental processing and change detection.
- Introducing automated pipeline scheduling.
- Adding pipeline monitoring and alerting.
- Building interactive dashboards using Power BI or another visualisation tool.
- Improving data standardisation and handling inconsistent source values.
- Adding more advanced customer and sales analytics.

## Conclusion

This project demonstrates the development of an end-to-end retail data engineering pipeline, from extracting transactional data to building a structured analytical warehouse and generating business insights.

It combines Python, PostgreSQL, SQL, and dbt to demonstrate practical data engineering concepts, including ETL/ELT workflows, incremental loading, dimensional modelling, data quality testing, and analytical SQL.



Developed as a Data Engineering Capstone Project.

