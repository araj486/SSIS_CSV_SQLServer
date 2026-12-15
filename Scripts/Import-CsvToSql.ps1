param(
    [string]$ServerInstance = "localhost",
    [string]$Database = "SSISDemo",
    [string]$CsvPath = ""
)

$ErrorActionPreference = "Stop"
if ([string]::IsNullOrWhiteSpace($CsvPath)) {
    $repoRoot = Split-Path -Parent $PSScriptRoot
    $CsvPath = Join-Path $repoRoot "Input\Employees.csv"
}
if (-not (Test-Path -LiteralPath $CsvPath)) { throw "CSV not found: $CsvPath" }

Add-Type -AssemblyName System.Data
$connString = "Server=$ServerInstance;Database=$Database;Integrated Security=True;TrustServerCertificate=True;"
$conn = New-Object System.Data.SqlClient.SqlConnection($connString)
$conn.Open()

try {
    $table = New-Object System.Data.DataTable
    [void]$table.Columns.Add("EmployeeID", [int])
    [void]$table.Columns.Add("FirstName", [string])
    [void]$table.Columns.Add("LastName", [string])
    [void]$table.Columns.Add("Email", [string])
    [void]$table.Columns.Add("Department", [string])
    [void]$table.Columns.Add("Salary", [decimal])
    [void]$table.Columns.Add("JoiningDate", [datetime])

    $rejects = New-Object System.Collections.Generic.List[object]
    $rowNum = 1
    foreach ($r in (Import-Csv -LiteralPath $CsvPath)) {
        $rowNum++
        try {
            if ([string]::IsNullOrWhiteSpace($r.FirstName) -or [string]::IsNullOrWhiteSpace($r.LastName)) {
                throw "FirstName and LastName are required."
            }
            $dr = $table.NewRow()
            $dr["EmployeeID"] = [int]$r.EmployeeID
            $dr["FirstName"] = [string]$r.FirstName
            $dr["LastName"] = [string]$r.LastName
            $dr["Email"] = if ($r.Email) { $r.Email } else { [DBNull]::Value }
            $dr["Department"] = if ($r.Department) { $r.Department } else { [DBNull]::Value }
            $dr["Salary"] = if ($r.Salary) { [decimal]::Parse($r.Salary, [Globalization.CultureInfo]::InvariantCulture) } else { [DBNull]::Value }
            $dr["JoiningDate"] = if ($r.JoiningDate) { [datetime]::ParseExact($r.JoiningDate, "yyyy-MM-dd", [Globalization.CultureInfo]::InvariantCulture) } else { [DBNull]::Value }
            [void]$table.Rows.Add($dr)
        } catch {
            $rejects.Add([pscustomobject]@{ RawRow = ($r | ConvertTo-Json -Compress); ErrorMessage = "CSV row $rowNum : $($_.Exception.Message)" })
        }
    }

    if ($table.Rows.Count -gt 0) {
        $bulk = New-Object System.Data.SqlClient.SqlBulkCopy($conn)
        $bulk.DestinationTableName = "dbo.Employee"
        $bulk.BatchSize = 5000
        $bulk.BulkCopyTimeout = 0
        foreach ($c in @("EmployeeID","FirstName","LastName","Email","Department","Salary","JoiningDate")) {
            [void]$bulk.ColumnMappings.Add($c, $c)
        }
        $bulk.WriteToServer($table)
        $bulk.Close()
    }

    foreach ($bad in $rejects) {
        $cmd = $conn.CreateCommand()
        $cmd.CommandText = "INSERT dbo.EmployeeImportReject(RawRow, ErrorMessage) VALUES (@raw, @err)"
        [void]$cmd.Parameters.Add("@raw", [System.Data.SqlDbType]::NVarChar, -1)
        [void]$cmd.Parameters.Add("@err", [System.Data.SqlDbType]::NVarChar, 2000)
        $cmd.Parameters["@raw"].Value = $bad.RawRow
        $cmd.Parameters["@err"].Value = $bad.ErrorMessage
        [void]$cmd.ExecuteNonQuery()
        $cmd.Dispose()
    }
    Write-Output "Import complete. Loaded=$($table.Rows.Count); Rejected=$($rejects.Count)"
} finally {
    $conn.Dispose()
}
