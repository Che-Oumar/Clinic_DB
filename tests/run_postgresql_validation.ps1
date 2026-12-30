$ErrorActionPreference = 'Stop'
$pgBin = 'C:\Program Files\PostgreSQL\19\bin'
$workspace = [IO.Path]::GetFullPath((Get-Location).Path)
$pgData = Join-Path $workspace '.pg_validation_tmp'
$logPath = Join-Path $workspace 'docs\postgresql_validation_log.txt'
$psql = Join-Path $pgBin 'psql.exe'
$pgctl = Join-Path $pgBin 'pg_ctl.exe'
$started = $false
function Invoke-PsqlFile([string]$FilePath, [string]$Description) {
    Add-Content -LiteralPath $logPath -Value "`n____________________ $Description ____________________" -Encoding utf8
    $result = & $psql -h 127.0.0.1 -p 55432 -U clinic_test -d postgres -v ON_ERROR_STOP=1 -f $FilePath 2>&1
    $code = $LASTEXITCODE
    $normalized = foreach ($line in $result) {
        $value = [string]$line
        if ($value -match '^[\s+\-]+$' -and $value.Contains('-')) { $value.Replace('-', '_') } else { $value }
    }
    $normalized | Out-String | Add-Content -LiteralPath $logPath -Encoding utf8
    if ($code -ne 0) { throw "$Description failed with psql exit code $code" }
}
try {
    if (Test-Path -LiteralPath $pgData) { throw "Validation directory already exists: $pgData" }
    'Validation target: disposable PostgreSQL 19 local cluster' | Set-Content -LiteralPath $logPath -Encoding utf8
    $result = & (Join-Path $pgBin 'initdb.exe') -D $pgData -U clinic_test --auth=trust --no-locale -E UTF8 2>&1
    $code = $LASTEXITCODE
    $result | Out-String | Add-Content -LiteralPath $logPath -Encoding utf8
    if ($code -ne 0) { throw "initdb failed with exit code $code" }
    & $pgctl -D $pgData -l (Join-Path $pgData 'server.log') -o '-h 127.0.0.1 -p 55432' start
    if ($LASTEXITCODE -ne 0) { throw "pg_ctl start failed with exit code $LASTEXITCODE" }
    $started = $true
    Invoke-PsqlFile 'tests\postgresql_local_setup.sql' 'Create local auth test stub'
    Invoke-PsqlFile 'database\PostgreSQL\postgres_rebuild.sql' 'Apply consolidated project rebuild'
    Invoke-PsqlFile 'database\PostgreSQL\postgres_rebuild.sql' 'Reapply consolidated project rebuild to verify repeatability'
    Invoke-PsqlFile 'tests\postgresql_smoke.sql' 'Run PostgreSQL constraints, triggers, transaction, and RLS checks'
    Invoke-PsqlFile 'database\PostgreSQL\postgres_reports.sql' 'Run all PostgreSQL reports'
    'LOCAL POSTGRESQL VALIDATION PASSED' | Add-Content -LiteralPath $logPath -Encoding utf8
}
catch {
    "VALIDATION ERROR: $_" | Add-Content -LiteralPath $logPath -Encoding utf8
    throw
}
finally {
    if ($started) {
        & $pgctl -D $pgData stop -m fast -w
    }
    $resolved = [IO.Path]::GetFullPath($pgData)
    $expected = [IO.Path]::GetFullPath((Join-Path $workspace '.pg_validation_tmp'))
    if ($resolved -eq $expected -and $resolved.StartsWith($workspace + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase) -and (Test-Path -LiteralPath $resolved)) {
        Remove-Item -LiteralPath $resolved -Recurse -Force
    }
}


