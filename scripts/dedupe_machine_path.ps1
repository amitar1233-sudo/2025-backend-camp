# Requires running as Administrator
$timestamp = Get-Date -Format 'yyyyMMddHHmmss'
$backupDir = Join-Path $PSScriptRoot 'path-backups'
if (-not (Test-Path $backupDir)) { New-Item -ItemType Directory -Path $backupDir | Out-Null }

function Is-Admin {
    $current = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($current)
    return $principal.IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)
}

if (-not (Is-Admin)) {
    Write-Error 'This script must be run as Administrator. Please re-run PowerShell as Administrator and retry.'
    exit 1
}

$machinePath = [Environment]::GetEnvironmentVariable('Path','Machine')
$backupMachineFile = Join-Path $backupDir "machine-path-backup-$timestamp.txt"
Set-Content -Path $backupMachineFile -Value $machinePath -Encoding UTF8
Write-Output "Backed up MACHINE PATH -> $backupMachineFile"

function Dedupe-PathString($path) {
    $arr = ($path -split ';' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
    $seen = @{}
    $out = @()
    foreach ($p in $arr) {
        $k = $p.ToLower()
        if (-not $seen.ContainsKey($k)) { $seen[$k] = $true; $out += $p }
    }
    return ($out -join ';')
}

$deduped = Dedupe-PathString $machinePath
if ($deduped -ne $machinePath) {
    Write-Output 'Applying deduplication to MACHINE PATH...'
    [Environment]::SetEnvironmentVariable('Path',$deduped,'Machine')
    Write-Output 'MACHINE PATH updated. New MACHINE PATH:'
    Write-Output $deduped
    Write-Output "Saved backup at: $backupMachineFile"
} else {
    Write-Output 'MACHINE PATH already deduplicated. No changes applied.'
}

Write-Output 'Done. Note: Open a new terminal session to pick up MACHINE PATH changes.'
