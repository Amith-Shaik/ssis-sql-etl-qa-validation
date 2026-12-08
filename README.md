# SSIS & SQL Server ETL QA Validation Suite

A local **SQL Server Integration Services (SSIS)** and **T-SQL QA Validation** project demonstrating ETL pipeline testing, bad-data quarantine, and post-load database verification.

---

## What This Project Does

1. **Control Flow (`LoadOrders.dtsx`):**
   - **Execute SQL Task:** Runs `TRUNCATE TABLE dbo.Orders;` before each load for idempotent test runs.
   - **Data Flow Task:** Ingests `data/orders.csv`, validates records, loads clean rows into SQL Server, and routes invalid rows to `data/error_rows.csv`.

2. **Data Flow & Data Quality Rules:**
   - **Flat File Source:** Reads 12 sample records from `data/orders.csv` (10 valid + 2 intentionally invalid: row `1005` missing `customer_email`, row `1007` with negative `order_amount`).
   - **Conditional Split (`Valid_Orders` vs `Conditional Split Default Output`):**
     - `Valid_Orders`: `!ISNULL(customer_email) && TRIM(customer_email) != "" && (DT_DECIMAL,2)order_amount > 0`
     - Default output: Quarantined to `data/error_rows.csv` via **Flat File Destination**.
   - **OLE DB Destination:** Loads the 10 valid records into `QA_ETL_Demo.dbo.Orders`.

3. **Post-Load SQL QA Validation (`sql/02_validation_queries.sql`):**
   - Confirms exact row count (`10`), zero `NULL`/blank emails, zero negative amounts, zero duplicate primary keys, and exact revenue sum (`1792.74`).

---

## Execution Results & Verification

| Check | Expected | Actual Result | Status |
| :--- | :---: | :---: | :---: |
| Source CSV Rows Read | 12 | 12 | Pass |
| Valid Rows Loaded (`dbo.Orders`) | 10 | 10 | Pass |
| Invalid Rows Quarantined (`error_rows.csv`) | 2 | 2 | Pass |
| Null / Blank Emails in `dbo.Orders` | 0 | 0 | Pass |
| Negative / Zero Amounts in `dbo.Orders` | 0 | 0 | Pass |
| Total Valid Revenue (`SUM(order_amount)`) | 1792.74 | 1792.74 | Pass |

### SSIS Data Flow Execution
![SSIS Data Flow Execution](Screenshots/ssis_data_flow.png)

### SSMS Post-Load SQL Validation
![SSMS Validation Results](Screenshots/ssms_validation_results.png)

---

## Setup & Execution Steps (Windows)

1. Run `sql/01_create_tables.sql` in **SSMS** to create `QA_ETL_Demo.dbo.Orders`.
2. Open `SSIS_Orders_ETL/SSIS_Orders_ETL.sln` in **Visual Studio** (with *SQL Server Integration Services Projects*).
3. Press **`F5`** to run `LoadOrders.dtsx` and verify `10` rows load into SQL Server and `2` rows write to `data/error_rows.csv`.
4. Run `sql/02_validation_queries.sql` in **SSMS** to verify data integrity.
