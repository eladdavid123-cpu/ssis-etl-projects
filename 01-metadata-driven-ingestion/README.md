# Metadata-Driven File Ingestion (SSIS, SQL Server)

An SSIS package that loads any number of CSV files from a folder. A file is loaded only if its columns match the target table. Other files are set aside, and every run ends with a report.

## Process

```mermaid
flowchart LR
    A[Data folder] --> B{Header matches<br/>SourceData?}
    B -->|yes| C[Load into SourceData] --> D[Move to Processed]
    B -->|no| E[Move to Wrong]
    D & E --> F[ETL_Report.csv]
    C --> G[SourceData.csv]
```

## ETL techniques

| Technique | How it is used |
|---|---|
| Metadata validation | The header of each file is compared with the columns of the target table |
| Dynamic extraction | A Foreach Loop handles any number of files with one flat file connection |
| Conditional routing | Precedence constraints send each file to the load or to the `Wrong` folder |
| Audit | A Row Count transformation feeds the report of every run |

## Details

- **Reference columns** are read from the metadata of the `SourceData` table, so there is no reference file to maintain. The comparison ignores letter case.
- **Load before move:** a file reaches `Processed` only after its rows were loaded.
- **Report:** file name, status, number of loaded rows and load time. It covers the latest run only.
- **Paths and connections** come from project parameters.
- A file that is delivered twice is loaded twice.

Example of `ETL_Report.csv`:

| FileName | Status | Records | LoadingDateTime |
|---|---|---|---|
| File1.csv | Processed | 10 | 2026-12-30 11:34:29 |
| File2.csv | Wrong | | |

## How to run

Requirements: SQL Server 2019 or later, the SSIS 2022 runtime, the SQL Server Native Client 11 provider, and Visual Studio 2022 with the SSIS extension.

1. Run `sql/01_create_database.sql`.
2. Copy the files in `sample-data/` to `C:\SSIS-1\Data`.
3. Open `ssis/HotelIngestion.sln` and execute `LoadHotelFiles.dtsx`.

| Parameter | Default | Meaning |
|---|---|---|
| `ServerName` | `localhost` | SQL Server instance |
| `DatabaseName` | `HotelIngestion` | Target database |
| `BaseFolder` | `C:\SSIS-1` | Folder that holds `Data`, `Processed`, `Wrong` and the exported files |
