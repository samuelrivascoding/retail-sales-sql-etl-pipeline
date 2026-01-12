USE RetailDW;
GO

/* Drop existing indexes */
DROP INDEX IF EXISTS IDX_FactSales_Date     ON DW.FactSales;
DROP INDEX IF EXISTS IDX_FactSales_Customer ON DW.FactSales;
DROP INDEX IF EXISTS IDX_FactSales_Product  ON DW.FactSales;
GO

/* Recreate indexes */
CREATE INDEX IDX_FactSales_Date     ON DW.FactSales(DateID);
CREATE INDEX IDX_FactSales_Customer ON DW.FactSales(CustomerID);
CREATE INDEX IDX_FactSales_Product  ON DW.FactSales(ProductID);
GO

/* Analytics Queries */

SELECT 
    p.ProductName, 
    SUM(f.TotalAmount) AS TotalSales
FROM DW.FactSales f
JOIN DW.DimProduct p ON f.ProductID = p.ProductID
GROUP BY p.ProductName
ORDER BY TotalSales DESC;
GO

-- Monthly sales by customer (corrected with Year + Month)
SELECT 
    c.Name, 
    d.Year,
    d.Month, 
    SUM(f.TotalAmount) AS MonthlySales
FROM DW.FactSales f
JOIN DW.DimCustomer c ON f.CustomerID = c.CustomerID
JOIN DW.DimDate d ON f.DateID = d.DateID
GROUP BY c.Name, d.Year, d.Month
ORDER BY c.Name, d.Year, d.Month;
GO
