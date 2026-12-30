# Daily Employee Data Load (SSIS, SQL Server)

An SSIS project that picks up a daily ZIP file, extracts it, loads employee data enriched with company details, along with hotels, products and suppliers, into SQL Server and archives the ZIP file. Every error is logged and exported, also when the load fails.

## Process

```mermaid
flowchart LR
    A[Create folders] --> B{ZIP file<br/>of today?}
    B -->|yes| C[Unzip and move] --> D[Load tables] --> E[Archive ZIP]
    B -->|missing or wrong date| L[Log table]
    C & D -.->|errors| L
    E --> F[Errors.csv]
    L --> F
```

| Package | What it does |
|---|---|
| `MainPackage` | Checks the ZIP file, runs the steps in order and always exports the error log |
| `01_CreateFolders` | Creates missing folders |
| `02_UnzipAndMove` | Extracts the ZIP file with 7-Zip and moves the files to the process folder |
| `03_LoadTables` | Loads the four files and deletes each one after it is loaded |
| `04_ExportErrors` | Exports the `Log` table to `Errors.csv` |

## ETL techniques

| Technique | How it is used |
|---|---|
| Staging | Files are extracted to a separate folder before they are loaded |
| Data enrichment | A Merge Join (left join) adds company details to every employee |
| Data cleansing | Derived Columns convert dates and remove quotes |
| Append load | Each daily file is added to the existing tables with a load timestamp |
| Error handling | `OnError` event handlers write to a log table |
| Master package | One package controls the order of the others |

## Details

- **Employees and companies** are joined inside the data flow, between two files, without loading the company file into the database. An employee with an unknown company is kept, with empty company fields.
- **Dates** in the source are month/day/year. They are converted explicitly, so the result does not depend on the regional settings of the computer.
- **Quotes** around hotel values are removed during the load.
- **`CreatedAt`** in every table records when the row was loaded.
- **Errors:** `OnError` handlers save the package, task, message and time. There are separate messages for an empty folder and for a file with the wrong date.
- **Archiving** happens only after all tables were loaded. If one table fails, the ZIP file stays in place. The other tables may already contain the rows of that day, so remove them before running again.

## How to run

Requirements: SQL Server 2019 or later, the SSIS 2022 runtime, the SQL Server Native Client 11 provider, 7-Zip, and Visual Studio 2022 with the SSIS extension.

1. Run `sql/01_create_database.sql`.
2. Run `sample-data/New-DailyZip.ps1`. It creates a ZIP file with the date of today in `C:\Staging\SharingFolder`.
3. Open `ssis/DailyStaging.sln` and execute `MainPackage.dtsx`.

| Parameter | Default | Meaning |
|---|---|---|
| `ServerName` | `localhost` | SQL Server instance |
| `DatabaseName` | `DailyStaging` | Target database |
| `StagingFolder` | `C:\Staging` | Root folder |
| `SharingFolderName`, `ProcessFolderName`, `ArchivedFolderName` | `SharingFolder`, `ProcessFolder`, `ArchivedFolder` | Folder names under `StagingFolder` |
| `SharingFolderPath` | empty | Full path of the sharing folder, when it is somewhere else |
| `SevenZipPath` | `C:\Program Files\7-Zip\7z.exe` | Path of 7-Zip |
