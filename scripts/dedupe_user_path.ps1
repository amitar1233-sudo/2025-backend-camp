$timestamp = Get-Date -Format 'yyyyMMddHHmmss'
$backupDir = Join-Path $PSScriptRoot 'path-backups'
if (-not (Test-Path $backupDir)) { New-Item -ItemType Directory -Path $backupDir | Out-Null }
$userPath = [Environment]::GetEnvironmentVariable('Path','User')
$machinePath = [Environment]::GetEnvironmentVariable('Path','Machine')
$backupUserFile = Join-Path $backupDir "user-path-backup-$timestamp.txt"
$backupMachineFile = Join-Path $backupDir "machine-path-backup-$timestamp.txt"
Set-Content -Path $backupUserFile -Value $userPath -Encoding UTF8
Set-Content -Path $backupMachineFile -Value $machinePath -Encoding UTF8
Write-Output "Backed up USER PATH -> $backupUserFile"
Write-Output "Backed up MACHINE PATH -> $backupMachineFile"
function Get-DupeInfo($path) {
    $arr = ($path -split ';' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
    $group = $arr | Group-Object -NoElement -AsHashTable -AsString -Property { $_.ToLower() }
    $dupes = $group.GetEnumerator() | Where-Object { $_.Value -gt 1 } | ForEach-Object { [PSCustomObject]@{ Path = $_.Name; Count = $_.Value } }
    return @{ Array = $arr; Dupes = $dupes }
}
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

Write-Output '---SCAN RESULTS---'
$userInfo = Get-DupeInfo $userPath
if ($userInfo.Dupes.Count -gt 0) {
    Write-Output 'Duplicate entries found in USER PATH:'
    $userInfo.Dupes | Format-Table -AutoSize
} else { Write-Output 'No duplicate entries found in USER PATH.' }

$machineInfo = Get-DupeInfo $machinePath
if ($machineInfo.Dupes.Count -gt 0) {
    Write-Output 'Duplicate entries found in MACHINE PATH (will NOT modify machine PATH):'
    $machineInfo.Dupes | Format-Table -AutoSize
} else { Write-Output 'No duplicate entries found in MACHINE PATH.' }

$dedupedUser = Dedupe-PathString $userPath
if ($dedupedUser -ne $userPath) {
    Write-Output '---ACTION---'
    Write-Output 'Applying deduplication to USER PATH...'
    [Environment]::SetEnvironmentVariable('Path',$dedupedUser,'User')
    Write-Output 'USER PATH updated. New USER PATH:'
    Write-Output $dedupedUser
    Write-Output "Saved backup at: $backupUserFile"
} else {
    Write-Output 'USER PATH already deduplicated. No changes applied.'
}

Write-Output '---SUGGESTED MACHINE PATH (preview only)---'
$dedupedMachine = Dedupe-PathString $machinePath
if ($dedupedMachine -ne $machinePath) {
    Write-Output 'If you want, run this as Administrator to update machine PATH. Preview:'
    Write-Output $dedupedMachine
} else {
    Write-Output 'Machine PATH is already deduplicated.'
}

Write-Output 'Done.'
Write-Output 'Note: Open a new terminal session to pick up USER PATH changes.'
