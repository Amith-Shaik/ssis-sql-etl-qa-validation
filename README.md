# SSIS & SQL Server ETL QA Validation Suite

A local **SQL Server Integration Services (SSIS)** and **T-SQL QA Validation** project demonstrating ETL pipeline testing, bad-data quarantine, and post-load database verification.

---

## What This Project Does

1. **Control Flow (`LoadOrders.dtsx`):**
   - **Execute SQL Task:** Runs `TRUNCATE TABLE dbo.Orders;` before each load for idempotent test runs.
   - **Data Flow Task:** Ingests `data/orders.csv`, validates records, loads clean rows into SQL Server, and routes invalid rows to an error CSV.

2. **Data Flow & Data Quality Rules:**
   - **Flat File Source:** Reads 12 sample records from `data/orders.csv` (10 valid + 2 intentionally invalid: row `1005` missing `customer_email`, row `1007` with negative `order_amount`).
   - **Conditional Split (`Valid_Orders` vs `Invalid_Orders`):**
     - `Valid_Orders`: `!ISNULL(customer_email) && TRIM(customer_email) != "" && order_amount > 0`
     - Default output (`Invalid_Orders`): Routed to `data/error_rows.csv` via **Flat File Destination**.
   - **OLE DB Destination:** Loads the 10 valid records into `QA_ETL_Demo.dbo.Orders`.

3. **Post-Load SQL QA Validation (`sql/02_validation_queries.sql`):**
   - Confirms exact row count (`10`), zero `NULL`/blank emails, zero negative amounts, zero duplicate primary keys, and exact revenue sum (`1702.74`).

---

## Setup & Execution Steps (Windows, Free Tools)

1. Run `sql/01_create_tables.sql` in **SSMS** to create `QA_ETL_Demo.dbo.Orders`.
2. Open **Visual Studio 2022** (with *SQL Server Integration Services Projects* extension) and create an **Integration Services Project** inside this folder.
3. Add the **Execute SQL Task** (`TRUNCATE TABLE dbo.Orders;`) connected to a **Data Flow Task**.
4. Inside the Data Flow:
   - Add **Flat File Source** pointing to `data/orders.csv`.
   - Add **Conditional Split** with the `Valid_Orders` condition above.
   - Connect `Valid_Orders` to **OLE DB Destination** (`QA_ETL_Demo.dbo.Orders`).
   - Connect default output (`Invalid_Orders`) to **Flat File Destination** (`data/error_rows.csv`).
5. Run the package (`F5`), verify 10 rows go to SQL Server and 2 rows go to `error_rows.csv`, then run `sql/02_validation_queries.sql` in **SSMS**.
