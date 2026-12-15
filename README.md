# SSIS CSV to SQL Server

A GitHub-ready starter repository for importing an employee CSV file into SQL Server.

## Repository structure

```text
SSIS_CSV_SQLServer/
├── SSIS_CSV_SQLServer.sln
├── README.md
├── .gitignore
├── SSISProject/
│   ├── SSISProject.dtproj
│   └── ImportEmployees.dtsx
├── Input/
│   └── Employees.csv
├── SQL/
│   └── 01_CreateTables.sql
├── Scripts/
│   └── Import-CsvToSql.ps1
└── docs/
    └── GITHUB_PUSH.md
```

## Prerequisites
- Windows machine
- Visual Studio 2019 or 2022
- SQL Server Integration Services Projects extension
- SQL Server and SSMS
- Windows PowerShell 5.1

## 1. Prepare SQL Server
Run `SQL/01_CreateTables.sql` in SSMS. The script creates the `SSISDemo` database and:
- `dbo.Employee`
- `dbo.EmployeeImportReject`

## 2. Configure the import
Edit `Scripts/Import-CsvToSql.ps1` and set `$ServerInstance` and `$Database` as needed. The default connection uses Windows Integrated Authentication. Do not commit passwords or tokens.

The script reads `Input/Employees.csv`, validates the expected columns and types, bulk loads valid rows, and records row-level conversion errors in `dbo.EmployeeImportReject`.

Expected CSV headers:

```csv
EmployeeID,FirstName,LastName,Email,Department,Salary,JoiningDate
```

`JoiningDate` format: `yyyy-MM-dd`.

## 3. Open in Visual Studio
1. Open `SSIS_CSV_SQLServer.sln`.
2. Install/enable the **SQL Server Integration Services Projects** extension.
3. Open `SSISProject/SSISProject.dtproj`.
4. Open `ImportEmployees.dtsx`.

### Package execution configuration
The included `.dtsx` is a package shell. To wire the importer in the SSIS designer, add an **Execute Process Task** to the Control Flow:

| Property | Value |
|---|---|
| Executable | `powershell.exe` |
| Arguments | `-NoProfile -ExecutionPolicy Bypass -File "$(Project::ProjectFolder)\Scripts\Import-CsvToSql.ps1"` |
| WorkingDirectory | Repository root |
| FailTaskIfReturnCodeIsNotSuccessValue | `True` |
| SuccessValue | `0` |

For a quick local run outside SSIS:

```powershell
.\Scripts\Import-CsvToSql.ps1 -ServerInstance "localhost" -Database "SSISDemo"
```

> This repository is a GitHub-ready starter, not a fully wired native SSIS Data Flow. For a native-only implementation, replace the process task with Flat File Source → Data Conversion → OLE DB Destination and configure SSIS error outputs.

## 4. Validate results

```sql
USE SSISDemo;
SELECT * FROM dbo.Employee;
SELECT * FROM dbo.EmployeeImportReject ORDER BY RejectID DESC;
```

## 5. Push to GitHub
See `docs/GITHUB_PUSH.md`.

## Production hardening
- Prefer native SSIS Data Flow for a fully SSIS-native deployment.
- Use SSIS project parameters and SSIS Catalog environments for environment-specific settings.
- Use least-privilege SQL credentials and secret storage.
- Add duplicate handling/upsert logic if the CSV may be reprocessed.
- Add operational logging, monitoring, and alerting.
