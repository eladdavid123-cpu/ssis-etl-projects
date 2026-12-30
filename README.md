# SSIS ETL Projects

Three ETL projects built with SQL Server Integration Services (SSIS) and T-SQL.

| Project | What it does | Main topics |
|---|---|---|
| [Metadata-Driven File Ingestion](01-metadata-driven-ingestion/) | Checks the columns of every incoming CSV file, loads the matching ones and reports the result per file | Metadata validation, file loops, audit report |
| [Daily Employee Data Load](02-daily-employee-data-load/) | Loads a daily ZIP file with employee, hotel, product and supplier data into SQL Server and logs every error | Staging, joins between files, transformations, error handling |
| [Employee History Warehouse](03-employee-history-warehouse/) | Keeps the full change history of employees and measures data completeness | SCD Type 2, change log, data quality |

Each folder has its own README, SQL setup script and sample data.

Built as part of a university course on data collection and management, and later revised and retested.

## Tools

SSIS 2022, SQL Server 2019, T-SQL, Visual Studio 2022

## Use of AI

I designed and built the original SSIS projects as course assignments. I later used Claude Code to review them, fix bugs, restructure parts of the packages, test the result and write the documentation.