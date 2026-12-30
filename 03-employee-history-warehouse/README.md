# Employee History Warehouse (SSIS, SQL Server)

An SSIS project that loads employee data from CSV files, keeps the full change history in a data warehouse table (Slowly Changing Dimension Type 2), logs every field change and measures data completeness.

Built as part of a university course on data collection and management, and later revised and retested.

## Process

```mermaid
flowchart LR
    A[Employees.csv] --> S[stg_Employees]
    B[Cities.csv] --> S
    S -->|merge| E[Employees]
    E -->|compare with current rows| L[Log]
    E -->|SCD Type 2| D[DWH_Employees]
    D -->|completeness| K[DWH_KPI]
    E & D & L & K --> C[CSV exports]
```

| Package | What it does |
|---|---|
| `MainPackage` | Runs the three packages in order, once or repeatedly on an interval |
| `01_LoadEmployees` | Joins employees to city names, calculates age, loads a staging table and merges it into `Employees` |
| `02_UpdateDWH` | Logs old and new values, applies SCD Type 2 and calculates the completeness metrics |
| `03_ExportToCsv` | Exports all tables to CSV |

## ETL techniques

| Technique | How it is used |
|---|---|
| Staging and merge | New files go to a staging table, and a T-SQL `MERGE` updates only the rows that changed |
| Slowly Changing Dimension Type 2 | Every version of an employee is kept, with start and end dates |
| Change tracking | Old and new values are written to a log table |
| Lookup data join | A Merge Join (left join) replaces city codes with city names |
| Data quality metrics | Completeness is calculated after every run |
| Scheduled repetition | A For Loop repeats the process on an interval |

## Details

- **History:** a changed employee gets a new row in `DWH_Employees`. The previous row is closed with an `End_Date` equal to the new row's `Effective_Date`, so periods never overlap.
- **Change log:** one row per change, with field name, old value and new value. If several fields of one employee change in the same run, only the first is logged. The full history is still in `DWH_Employees`.
- **Data quality:** `DefectedRecords` is the share of current employees with at least one missing value. `DefectedDataItems` is the share of missing cells, over six fields (all except the employee number).
- **Missing values:** empty or unknown city codes are kept as missing instead of dropping the employee. A salary of 0 counts as missing. A missing birth date appears in the log as `1900-01-01`.
- **Errors:** `OnError` handlers write failures to the `Errors` table.

## How to run

Requirements: SQL Server 2019 or later, the SSIS 2022 runtime, the SQL Server Native Client 11 provider, and Visual Studio 2022 with the SSIS extension.

1. Run `sql/01_create_database.sql`.
2. Copy the files in `sample-data/` to `C:\Data`.
3. Open `ssis/EmployeesDW.sln` and execute `MainPackage.dtsx`.
4. Edit `Employees.csv` and run it again to see the history and the log.

Project parameters:

| Parameter | Default | Meaning |
|---|---|---|
| `ServerName` | `localhost` | SQL Server instance |
| `DatabaseName` | `EmployeesDW` | Target database |
| `DataFolder` | `C:\Data` | Input and output folder |
| `MaxRuns` | `1` | How many times to repeat the process |
| `IntervalSeconds` | `60` | Pause between runs |
