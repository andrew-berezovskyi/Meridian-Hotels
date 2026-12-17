[CmdletBinding()]
param([string]$Server = 'localhost')

$ErrorActionPreference = 'Stop'
if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) {
    throw 'sqlcmd was not found. Install the Microsoft SQL Server command-line tools and restart the terminal.'
}
$repoRoot = Split-Path $PSScriptRoot -Parent
Push-Location $repoRoot
try {
    # Integrated Windows authentication; trust the local development certificate.
    & sqlcmd -S $Server -E -C -b -V 16 -f 65001 -i 'database/Install.sql'
    if ($LASTEXITCODE -ne 0) {
        throw 'Database installation failed. See the SQL error above. No existing database is automatically deleted; a failed new installation may be partial.'
    }
    Write-Host 'HotelManagement installed and smoke tests passed.' -ForegroundColor Green
}
finally {
    Pop-Location
}
