USE RetailDW;
GO

/* Reset tables */
DELETE FROM DW.FactSales;
DELETE FROM DW.DimCustomer;
DELETE FROM DW.DimProduct;
DELETE FROM DW.DimDate;

TRUNCATE TABLE Staging.SalesRaw;
TRUNCATE TABLE Staging.ProductRaw;
TRUNCATE TABLE Staging.CustomerRaw;
GO

/* BULK INSERT, change depending on path*/
BULK INSERT Staging.SalesRaw
FROM 'C:\ETL\Data\business(sales).csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    FIRSTROW = 2
);
GO

BULK INSERT Staging.ProductRaw
FROM 'C:\ETL\Data\business(products).csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    FIRSTROW = 2
);
GO

BULK INSERT Staging.CustomerRaw
FROM 'C:\ETL\Data\business(customers).csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    FIRSTROW = 2
);
GO

/* Populate Dimensions */

INSERT INTO DW.DimCustomer
(CustomerID, Name, Email, SignupDate, Country, Segment)
SELECT
    CustomerID,
    Name,
    Email,
    TRY_CONVERT(date, SignupDate, 101),
    Country,
    Segment
FROM Staging.CustomerRaw
WHERE CustomerID IS NOT NULL;
GO

INSERT INTO DW.DimProduct
(ProductID, ProductName, Category, Price)
SELECT
    ProductID,
    ProductName,
    Category,
    TRY_CONVERT(decimal(10,2), REPLACE(Price,'$',''))
FROM Staging.ProductRaw
WHERE ProductID IS NOT NULL;
GO

INSERT INTO DW.DimDate
(DateID, DateValue, Year, Month, Day, Quarter)
SELECT DISTINCT
    CAST(CONVERT(varchar(8), d, 112) AS int),  -- YYYYMMDD
    d,
    YEAR(d),
    MONTH(d),
    DAY(d),
    DATEPART(quarter, d)
FROM (
    SELECT TRY_CONVERT(date, SaleDate, 101) AS d
    FROM Staging.SalesRaw
) x
WHERE d IS NOT NULL;
GO

/* Populate FactSales */
INSERT INTO DW.FactSales
(
    SaleID,
    DateID,
    CustomerID,
    ProductID,
    Quantity,
    UnitPrice
)
SELECT
    s.SaleID,
    CAST(CONVERT(varchar(8), d.DateValue, 112) AS int),
    s.CustomerID,
    s.ProductID,
    TRY_CONVERT(int, s.Quantity),
    TRY_CONVERT(decimal(10,2), s.UnitPrice)
FROM Staging.SalesRaw s
JOIN DW.DimCustomer c ON s.CustomerID = c.CustomerID
JOIN DW.DimProduct  p ON s.ProductID  = p.ProductID
JOIN DW.DimDate     d ON d.DateValue = TRY_CONVERT(date, s.SaleDate, 101)
WHERE s.SaleID IS NOT NULL;
GO

/* Indexes */
DROP INDEX IF EXISTS IDX_FactSales_Date ON DW.FactSales;
DROP INDEX IF EXISTS IDX_FactSales_Customer ON DW.FactSales;
DROP INDEX IF EXISTS IDX_FactSales_Product ON DW.FactSales;
GO

CREATE INDEX IDX_FactSales_Date     ON DW.FactSales(DateID);
CREATE INDEX IDX_FactSales_Customer ON DW.FactSales(CustomerID);
CREATE INDEX IDX_FactSales_Product  ON DW.FactSales(ProductID);
GO

/* Validation */
SELECT 'Customer' AS Tbl, COUNT(*) FROM DW.DimCustomer
UNION ALL
SELECT 'Product', COUNT(*) FROM DW.DimProduct
UNION ALL
SELECT 'Date', COUNT(*) FROM DW.DimDate
UNION ALL
SELECT 'Fact', COUNT(*) FROM DW.FactSales;
GO

/* Analytics */
-- Total sales by product
SELECT p.ProductName, SUM(f.TotalAmount) AS TotalSales
FROM DW.FactSales f
JOIN DW.DimProduct p ON f.ProductID = p.ProductID
GROUP BY p.ProductName
ORDER BY TotalSales DESC;
GO

-- Monthly sales by customer (corrected with Year + Month)
SELECT c.Name, d.Year, d.Month, SUM(f.TotalAmount) AS MonthlySales
FROM DW.FactSales f
JOIN DW.DimCustomer c ON f.CustomerID = c.CustomerID
JOIN DW.DimDate d ON f.DateID = d.DateID
GROUP BY c.Name, d.Year, d.Month
ORDER BY c.Name, d.Year, d.Month;
GO
