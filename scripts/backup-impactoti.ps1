$ErrorActionPreference = "Stop"

$mysqldump = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqldump.exe"
$backupFolder = Join-Path $PSScriptRoot "..\respaldos"
$backupFolder = [System.IO.Path]::GetFullPath($backupFolder)

$logFolder = Join-Path $PSScriptRoot "..\logs"
$logFolder = [System.IO.Path]::GetFullPath($logFolder)

New-Item -ItemType Directory -Force -Path $backupFolder | Out-Null
New-Item -ItemType Directory -Force -Path $logFolder | Out-Null

$logFile = Join-Path $logFolder "backup-programado.log"

function Write-BackupLog {
    param([string]$Message)
    $line = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') - $Message"
    Add-Content -Path $logFile -Value $line
    Write-Host $line
}

try {
    Write-BackupLog "INICIO DEL RESPALDO"

    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $backupFile = Join-Path $backupFolder "helpdesk_ti_$timestamp.sql"

    if (-not (Test-Path $mysqldump)) {
        throw "No se encontro mysqldump."
    }

    & $mysqldump --login-path=impactoti-backup --host=localhost --no-tablespaces --single-transaction --routines --triggers --databases helpdesk_ti "--result-file=$backupFile"

    if ($LASTEXITCODE -ne 0) {
        throw "mysqldump termino con codigo $LASTEXITCODE."
    }

    if (-not (Test-Path $backupFile) -or (Get-Item $backupFile).Length -eq 0) {
        throw "El archivo de respaldo esta vacio."
    }

    $size = (Get-Item $backupFile).Length
    Write-BackupLog "RESPALDO GENERADO CORRECTAMENTE: $backupFile ($size bytes)"
}
catch {
    Write-BackupLog "ERROR: $($_.Exception.Message)"
    exit 1
}
