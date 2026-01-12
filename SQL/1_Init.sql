CREATE DATABASE RetailDW;
GO

USE RetailDW;
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'Staging')
    EXEC('CREATE SCHEMA Staging');
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'DW')
    EXEC('CREATE SCHEMA DW');
GO

IF OBJECT_ID('Staging.CustomerRaw', 'U') IS NULL
CREATE TABLE Staging.CustomerRaw (
    CustomerID INT,
    Name NVARCHAR(100),
    Email NVARCHAR(100),
    SignupDate NVARCHAR(50),
    Country NVARCHAR(50),
    Segment NVARCHAR(50)
);
GO

IF OBJECT_ID('Staging.ProductRaw', 'U') IS NULL
CREATE TABLE Staging.ProductRaw (
    ProductID INT,
    ProductName NVARCHAR(100),
    Category NVARCHAR(50),
    Price NVARCHAR(50)
);
GO

IF OBJECT_ID('Staging.SalesRaw', 'U') IS NULL
CREATE TABLE Staging.SalesRaw (
    SaleID INT,
    CustomerID INT,
    ProductID INT,
    SaleDate NVARCHAR(50),
    Quantity NVARCHAR(50),
    UnitPrice NVARCHAR(50)
);
GO

IF OBJECT_ID('DW.DimCustomer', 'U') IS NULL
CREATE TABLE DW.DimCustomer(
    CustomerID INT PRIMARY KEY,
    Name NVARCHAR(100),
    Email NVARCHAR(100),
    SignupDate DATE,
    Country NVARCHAR(50),
    Segment NVARCHAR(50)
);
GO

IF OBJECT_ID('DW.DimProduct', 'U') IS NULL
CREATE TABLE DW.DimProduct(
    ProductID INT PRIMARY KEY,
    ProductName NVARCHAR(100),
    Category NVARCHAR(50),
    Price DECIMAL(10,2)
);
GO

IF OBJECT_ID('DW.DimDate', 'U') IS NULL
CREATE TABLE DW.DimDate(
    DateID INT PRIMARY KEY,
    DateValue DATE,
    Year INT,
    Month INT,
    Day INT,
    Quarter INT
);
GO

IF OBJECT_ID('DW.FactSales', 'U') IS NULL
CREATE TABLE DW.FactSales(
    SaleID INT PRIMARY KEY,
    DateID INT FOREIGN KEY REFERENCES DW.DimDate(DateID),
    CustomerID INT FOREIGN KEY REFERENCES DW.DimCustomer(CustomerID),
    ProductID INT FOREIGN KEY REFERENCES DW.DimProduct(ProductID),
    Quantity INT,
    UnitPrice DECIMAL(10,2),
    TotalAmount AS (Quantity * UnitPrice) PERSISTED
);
GO
