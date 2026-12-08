-- Run this in SQL Server Management Studio (SSMS)
IF DB_ID('QA_ETL_Demo') IS NULL
BEGIN
    CREATE DATABASE QA_ETL_Demo;
END
GO

USE QA_ETL_Demo;
GO

IF OBJECT_ID('dbo.Orders', 'U') IS NOT NULL
    DROP TABLE dbo.Orders;
GO

CREATE TABLE dbo.Orders (
    order_id       INT            NOT NULL PRIMARY KEY,
    customer_name  VARCHAR(100)   NOT NULL,
    customer_email VARCHAR(150)   NOT NULL,
    order_amount   DECIMAL(10, 2) NOT NULL,
    order_status   VARCHAR(30)    NOT NULL,
    order_date     DATE           NOT NULL,
    loaded_at      DATETIME2      NOT NULL DEFAULT SYSDATETIME()
);
GO
