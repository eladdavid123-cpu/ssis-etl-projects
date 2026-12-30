-- Creates the EmployeesDW database used by the SSIS packages.
-- Safe to run more than once: existing objects are kept.
IF DB_ID('EmployeesDW') IS NULL CREATE DATABASE EmployeesDW;
GO
USE EmployeesDW;
GO
-- Raw copy of the latest Employees.csv, emptied on every load
IF OBJECT_ID('dbo.stg_Employees') IS NULL
CREATE TABLE dbo.stg_Employees (
    Emp_No INT NOT NULL PRIMARY KEY,
    Name VARCHAR(100), DOB DATE, Gender VARCHAR(100), Salary INT,
    City VARCHAR(100), Age INT, UpdateDateTime DATETIME
);
-- Current state of every employee
IF OBJECT_ID('dbo.Employees') IS NULL
CREATE TABLE dbo.Employees (
    Emp_No INT NOT NULL PRIMARY KEY,
    Name VARCHAR(100), DOB DATE, Gender VARCHAR(100), Salary INT,
    City VARCHAR(100), Age INT, UpdateDateTime DATETIME
);
-- Full history, SCD Type 2
IF OBJECT_ID('dbo.DWH_Employees') IS NULL
CREATE TABLE dbo.DWH_Employees (
    DWH_Employee_ID INT IDENTITY(1,1) PRIMARY KEY,
    Emp_no INT NOT NULL,
    Name VARCHAR(100), DOB DATE, Gender VARCHAR(255), Salary INT,
    Age INT, City VARCHAR(255),
    Effective_Date DATETIME, End_Date DATETIME, Current_Flag CHAR(1)
);
-- One row per changed field
IF OBJECT_ID('dbo.Log') IS NULL
CREATE TABLE dbo.Log (
    Emp_no INT NOT NULL, FieldName VARCHAR(255),
    OldValue VARCHAR(255), NewValue VARCHAR(255), UpdateDateTime DATETIME NOT NULL
);
-- Completeness metrics, one row per run
IF OBJECT_ID('dbo.DWH_KPI') IS NULL
CREATE TABLE dbo.DWH_KPI (
    DefectedDataItems VARCHAR(100), DefectedRecords VARCHAR(100), UpdateDateTime DATETIME
);
IF OBJECT_ID('dbo.Errors') IS NULL
CREATE TABLE dbo.Errors (
    PackageName VARCHAR(255), TaskName VARCHAR(255),
    Error_Message VARCHAR(8000), Error_Time DATETIME
);
GO
-- Applies the staged file to Employees: inserts new employees and updates only
-- rows in which at least one field really changed.
-- Missing values: '' for text, 0 for Salary and Age, NULL for DOB.
CREATE OR ALTER PROCEDURE dbo.usp_MergeStagingIntoEmployees
AS
BEGIN
    SET NOCOUNT ON;
    -- Whole seconds, so the same timestamp survives the trip through SSIS
    DECLARE @Now DATETIME = CAST(SYSDATETIME() AS DATETIME2(0));

    MERGE dbo.Employees AS t
    USING (
        SELECT Emp_No, ISNULL(Name, '') AS Name,
               NULLIF(DOB, '18991230') AS DOB,      -- SSIS reads an empty date as 1899-12-30
               ISNULL(Gender, '') AS Gender, ISNULL(Salary, 0) AS Salary,
               ISNULL(City, '') AS City,            -- empty or unknown city code
               CASE WHEN NULLIF(DOB, '18991230') IS NULL THEN 0 ELSE Age END AS Age
        FROM dbo.stg_Employees
    ) AS s ON t.Emp_No = s.Emp_No
    WHEN MATCHED AND EXISTS (
        SELECT s.Name, s.DOB, s.Gender, s.Salary, s.City, s.Age
        EXCEPT
        SELECT t.Name, t.DOB, t.Gender, t.Salary, t.City, t.Age
    ) THEN UPDATE SET Name = s.Name, DOB = s.DOB, Gender = s.Gender, Salary = s.Salary,
                      City = s.City, Age = s.Age, UpdateDateTime = @Now
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (Emp_No, Name, DOB, Gender, Salary, City, Age, UpdateDateTime)
        VALUES (s.Emp_No, s.Name, s.DOB, s.Gender, s.Salary, s.City, s.Age, @Now);
END;
GO
