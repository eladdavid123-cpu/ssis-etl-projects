-- Creates the HotelIngestion database. Safe to run more than once.
IF DB_ID('HotelIngestion') IS NULL CREATE DATABASE HotelIngestion;
GO
USE HotelIngestion;
GO
-- Target table. Its column names are the reference that every file is checked against.
IF OBJECT_ID('dbo.SourceData') IS NULL
CREATE TABLE dbo.SourceData (
    HotelID INT, HotelName VARCHAR(100), HotelCategory VARCHAR(100),
    City VARCHAR(100), Country VARCHAR(100), Address VARCHAR(100)
);
-- Result of the latest run, one row per file
IF OBJECT_ID('dbo.ETLReport') IS NULL
CREATE TABLE dbo.ETLReport (
    FileName VARCHAR(100), Status VARCHAR(100), Records INT, LoadingDateTime DATETIME
);
GO
