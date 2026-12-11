[CmdletBinding()]
param(
    [string]$HostName = "127.0.0.1",
    [int]$Port = 3307,
    [string]$UserName = "capstone_app",
    [string]$Database = "infoman1_vetclinic_finals",
    [string]$OutputDirectory = ".\backups",
    [string]$MySqlBin = "C:\Program Files\MySQL\MySQL Server 8.0\bin"
)

$ErrorActionPreference = "Stop"

$dumpExe = Join-Path $MySqlBin "mysqldump.exe"
if (-not (Test-Path -LiteralPath $dumpExe)) {
    throw "mysqldump.exe not found at: $dumpExe. Update -MySqlBin to your MySQL 8 bin folder."
}

New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$backupFile = Join-Path (Resolve-Path $OutputDirectory) "$Database`_$timestamp.sql"

Write-Host "Creating a logical backup of schema '$Database' from $HostName`:$Port."
Write-Host "The password will be requested by mysqldump. It is not stored in this script."
Write-Host "Output: $backupFile"

# --password without a value causes the MySQL client to prompt interactively.
# No password is placed in the command arguments or committed source.
$dumpArgs = @(
    "--host=$HostName",
    "--port=$Port",
    "--user=$UserName",
    "--password",
    "--single-transaction",
    "--routines",
    "--triggers",
    "--events",
    "--hex-blob",
    "--default-character-set=utf8mb4",
    "--result-file=$backupFile",
    $Database
)

& $dumpExe @dumpArgs
$exitCode = $LASTEXITCODE

if ($exitCode -ne 0) {
    if (Test-Path -LiteralPath $backupFile) {
        Remove-Item -LiteralPath $backupFile -Force
    }
    throw "mysqldump failed with exit code $exitCode."
}

if (-not (Test-Path -LiteralPath $backupFile)) {
    throw "mysqldump returned success but the backup file was not found."
}

$fileInfo = Get-Item -LiteralPath $backupFile
if ($fileInfo.Length -le 0) {
    Remove-Item -LiteralPath $backupFile -Force
    throw "Backup file is empty."
}

Write-Host ""
Write-Host "Backup generated successfully."
Write-Host "File: $($fileInfo.FullName)"
Write-Host "Bytes: $($fileInfo.Length)"
Write-Host "Next: restore this file into a SEPARATE disposable schema and run restore_verify.sql."
Write-Host "A generated dump is not a verified restore until the restore test succeeds."
