$nodePath = 'C:\Program Files\nodejs'
$userPath = [Environment]::GetEnvironmentVariable('Path','User')
$machinePath = [Environment]::GetEnvironmentVariable('Path','Machine')
Write-Output '---USER PATH---'
Write-Output $userPath
Write-Output '---MACHINE PATH---'
Write-Output $machinePath
if ($userPath -and $userPath.IndexOf($nodePath,[System.StringComparison]::OrdinalIgnoreCase) -ge 0) {
    Write-Output 'RESULT: Already in USER PATH'
} elseif ($machinePath -and $machinePath.IndexOf($nodePath,[System.StringComparison]::OrdinalIgnoreCase) -ge 0) {
    Write-Output 'RESULT: Present in MACHINE PATH but not USER PATH. Will add to USER PATH for convenience.'
    if ([string]::IsNullOrEmpty($userPath)) { $new=$nodePath } else { $new = $userPath + ';' + $nodePath }
    [Environment]::SetEnvironmentVariable('Path',$new,'User')
    Write-Output 'ACTION: Added to USER PATH'
} else {
    Write-Output 'RESULT: Not found in USER or MACHINE PATH. Adding to USER PATH.'
    if ([string]::IsNullOrEmpty($userPath)) { $new=$nodePath } else { $new = $userPath + ';' + $nodePath }
    [Environment]::SetEnvironmentVariable('Path',$new,'User')
    Write-Output 'ACTION: Added to USER PATH'
}
Write-Output '---FINAL USER PATH---'
Write-Output [Environment]::GetEnvironmentVariable('Path','User')
