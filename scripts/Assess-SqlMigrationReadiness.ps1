<#
.SYNOPSIS
    Audits an on-premises SQL Server instance for Azure SQL Managed Instance readiness & sizing.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$SqlInstance,
    [string]$OutputJson = ".\sql-mi-readiness-$(Get-Date -Format 'yyyyMMdd').json"
)

$ErrorActionPreference = 'Stop'

$query = @"
SELECT
    @@SERVERNAME AS ServerName,
    CAST(SERVERPROPERTY('ProductVersion') AS nvarchar(50)) AS ProductVersion,
    CAST(SERVERPROPERTY('Edition') AS nvarchar(100)) AS Edition,
    (SELECT COUNT(*) FROM sys.databases WHERE database_id > 4) AS UserDatabaseCount,
    (SELECT CAST(SUM(size) * 8.0 / 1024 / 1024 AS decimal(10,2)) FROM sys.master_files WHERE database_id > 4) AS TotalDataSizeGB,
    (SELECT COUNT(*) FROM sys.server_principals WHERE type = 'S' AND is_disabled = 0) AS ActiveSqlLogins,
    (SELECT COUNT(*) FROM sys.servers WHERE is_linked = 1) AS LinkedServerCount;
"@

$result = Invoke-Sqlcmd -ServerInstance $SqlInstance -Query $query -TrustServerCertificate
$summary = [PSCustomObject]@{
    ServerName        = $result.ServerName
    ProductVersion    = $result.ProductVersion
    Edition           = $result.Edition
    UserDatabaseCount = $result.UserDatabaseCount
    TotalDataSizeGB   = $result.TotalDataSizeGB
    ActiveSqlLogins   = $result.ActiveSqlLogins
    LinkedServerCount = $result.LinkedServerCount
    RecommendedTier   = if ($result.TotalDataSizeGB -gt 2048) { 'BusinessCritical (Gen5)' } else { 'GeneralPurpose (Gen5)' }
}

$summary | ConvertTo-Json -Depth 3 | Set-Content -Path $OutputJson -Encoding UTF8
$summary | Format-List
