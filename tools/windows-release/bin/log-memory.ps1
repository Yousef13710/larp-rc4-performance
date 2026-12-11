param([int]$GameProcessId)

$process = Get-Process -Id $GameProcessId -ErrorAction SilentlyContinue
if (!$process) { exit }
$log = Join-Path (Split-Path -Parent $PSScriptRoot) 'logs\memory.csv'
while (!$process.HasExited) {
    $process.Refresh()
    if ($process.HasExited) { break }
    $memory = Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory -ErrorAction SilentlyContinue
    [pscustomobject]@{
        timestamp = (Get-Date).ToString('o')
        process_id = $GameProcessId
        working_set_mib = [math]::Round($process.WorkingSet64 / 1MB, 1)
        private_commit_mib = [math]::Round($process.PrivateMemorySize64 / 1MB, 1)
        system_available_mib = $memory.AvailableMBytes
        system_commit_mib = $(if ($memory) { [math]::Round($memory.CommittedBytes / 1MB, 1) })
        system_commit_limit_mib = $(if ($memory) { [math]::Round($memory.CommitLimit / 1MB, 1) })
        system_pages_input_per_sec = $memory.PagesInputPersec
    } | Export-Csv -LiteralPath $log -Append -NoTypeInformation
    Start-Sleep -Seconds 5
}
