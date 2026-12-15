# Push this project to GitHub

## Option A – GitHub website
1. Create a new empty repository on GitHub, for example `ssis-csv-to-sqlserver`.
2. Extract this ZIP locally.
3. Open the extracted `SSIS_CSV_SQLServer` folder.
4. Upload the folder contents to the new repository (or use Git below).

## Option B – Git command line
Open PowerShell in the `SSIS_CSV_SQLServer` folder:

```powershell
git init
git add .
git commit -m "Initial SSIS CSV to SQL Server solution"
git branch -M main
git remote add origin https://github.com/<YOUR-USERNAME>/ssis-csv-to-sqlserver.git
git push -u origin main
```

Replace `<YOUR-USERNAME>` with your GitHub username and use the URL of the repository you created.

## Later updates
```powershell
git add .
git commit -m "Update SSIS CSV import"
git push
```

Never commit PATs, passwords, production connection strings, or sensitive CSV data.
