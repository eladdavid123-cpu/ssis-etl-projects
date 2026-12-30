-- Creates the DailyStaging database. Safe to run more than once.
IF DB_ID('DailyStaging') IS NULL CREATE DATABASE DailyStaging;
GO
USE DailyStaging;
GO
-- CreatedAt is filled by its default when a row is loaded
IF OBJECT_ID('dbo.Employee') IS NULL
CREATE TABLE dbo.Employee (
    Emp_No INT, Name VARCHAR(100), DOB DATE, Gender VARCHAR(100), Salary INT,
    Company VARCHAR(255), City VARCHAR(100), State VARCHAR(100), Email VARCHAR(255),
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
);
IF OBJECT_ID('dbo.Hotel') IS NULL
CREATE TABLE dbo.Hotel (
    HotelID INT, HotelName VARCHAR(255), HotelCategory VARCHAR(255), City VARCHAR(255),
    Country VARCHAR(255), Address VARCHAR(255), Coordinates VARCHAR(255),
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
);
IF OBJECT_ID('dbo.Product') IS NULL
CREATE TABLE dbo.Product (
    ProductID INT, PName VARCHAR(255), SID INT, CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
);
IF OBJECT_ID('dbo.Supplier') IS NULL
CREATE TABLE dbo.Supplier (
    SID INT, CompanyName VARCHAR(255), CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
);
-- Every error, with the package and task it came from
IF OBJECT_ID('dbo.Log') IS NULL
CREATE TABLE dbo.Log (
    PackageName NVARCHAR(255), TaskName NVARCHAR(255), Message NVARCHAR(MAX), ErrorTime DATETIME
);
GO
