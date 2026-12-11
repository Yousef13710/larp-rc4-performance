# Starts the game with the program in this folder, in its window, and waits for it to end. Started by rc4-performance-series-s.cmd.
#
# The game's folder is read from game-dir.txt (configure.cmd writes it), the frame-rate cap and the
# stream budget from options.ini, both in the package's folder, at each launch. The shader cache, the
# game's saves and settings, and the log stay there too: cache\, data\, logs\play.log (written anew at
# each launch).
param([switch]$Intro, [switch]$SeriesS, [switch]$HardwareRt, [switch]$StockLookups, [switch]$GpuTimings, [string]$InputScript, [switch]$NoDirectUpload, [switch]$NoNativeFp16, [switch]$HostFloat, [switch]$PackCopies, [switch]$IeeeMul, [ValidateRange(1, 32)][int]$CompileWorkers = 10, [switch]$FullSunShadows, [switch]$StockPhaseOrder)
$ErrorActionPreference = 'Stop'
$bin = $PSScriptRoot
$here = Split-Path -Parent $bin

$gameFile = Join-Path $here 'game-dir.txt'
if (-not (Test-Path $gameFile)) { throw 'no game-dir.txt: run configure.cmd first' }
$gameDir = (Get-Content $gameFile -TotalCount 1).Trim()
$title = Join-Path $gameDir 'game_scarlett_master.exe'
if (-not (Test-Path $title)) { throw "no game at ${title}: run configure.cmd again" }

# options.ini: `key = value` lines, `;` starts a comment. A key left out keeps the value below.
$ini = Join-Path $here 'options.ini'
$opt = @{ frame_rate = '60'; stream_budget = 'default'; fsr_fg_version = 'default' }
if (Test-Path $ini) {
    foreach ($line in Get-Content $ini) {
        $t = ($line -replace '[;#].*$', '').Trim()
        if (-not $t) { continue }
        $k, $v = $t -split '=', 2 | ForEach-Object { $_.Trim().ToLowerInvariant() }
        if ($null -eq $v -or -not $opt.ContainsKey($k)) { throw "${ini}: not an option: $line" }
        $opt[$k] = $v
    }
}
if ($opt['frame_rate'] -notin '30', '40', '60') {
    throw "${ini}: frame_rate is 30, 40 or 60, not $($opt['frame_rate'])"
}
if ($opt['stream_budget'] -notmatch '^(default|[1-9][0-9]{0,6})$') {
    throw "${ini}: stream_budget is default or a number of MB (as 2000), not $($opt['stream_budget'])"
}
if ($opt['fsr_fg_version'] -notmatch '^(default|[0-9]+(\.[0-9]+){0,2})$') {
    throw "${ini}: fsr_fg_version is default or a version (as 3.1), not $($opt['fsr_fg_version'])"
}

# Only these switches: none taken over from the shell this is started in.
Get-ChildItem env:LARP_* | ForEach-Object { Remove-Item "env:$($_.Name)" }
$env:LARP_CACHE_DIR = Join-Path $here 'cache'
$env:LARP_DATA_DIR = Join-Path $here 'data'
$env:LARP_PERF_OVERLAY = 'medium'
$env:LARP_PRELOAD_THREADS = [string]$CompileWorkers
if ($NoDirectUpload) { $env:LARP_FED_DIRECT = '0' }
if ($IeeeMul) { $env:LARP_IEEE_MUL = '1' }
if (!$NoNativeFp16) { $env:LARP_FP16_FULL = '1' }
if ($HostFloat) { $env:LARP_HOST_FLOAT = '1' }
if ($PackCopies) { $env:LARP_PACK_COPIES = '1' }
$env:LARP_LOG = 'warn,larp=info,larp_gpu::host=info,larp_gpu::draw=info,larp_gpu::rt=info,larp_gpu::pipeline::make=info,larp_gpu::pipeline::blobs=info,larp_gpu::submitzones=info,larp_gpu::resource=info,larp_gpu::descriptor::host=info'
if (!$HardwareRt) { $env:LARP_HW_RT = '0' }
if (!$StockLookups) {
    $env:LARP_TEXTURE_AT_CACHE = '1'
    $env:LARP_COPY_MEMO = '1'
}
$env:LARP_KEEP_WORLD_LOAD = '1'
if ($GpuTimings) {
    $env:LARP_CARD_TIMES = '1'
    $env:LARP_LOG += ',larp_gpu::cardzones=info'
}
if ($InputScript) {
    $env:LARP_INPUT_SCRIPT = (Resolve-Path -LiteralPath $InputScript).Path
    $env:LARP_CONTROLS = 'pad'
}
$env:LARP_FRAME_GENERATION = 'off'
if ($SeriesS -and !$FullSunShadows) { $env:LARP_FAR_SUN_SHADOWS = '1' }
if (!$StockPhaseOrder) { $env:LARP_PHASE_ORDER = '1' }
$env:LARP_DISPLAY_MODE = 'fullscreen'
$env:LARP_MOUSE_CAMERA = 'direct'
if (!$InputScript) { $env:LARP_CONTROLS = 'mnk' }
$env:LARP_VEHICLE_AUTO_CENTER = '0'
$env:LARP_FRAME_RATE = $opt['frame_rate']
$env:LARP_DLSS_PATH = Join-Path $bin 'dlss'
$env:LARP_FSR_PATH = Join-Path $bin 'fsr'
$env:LARP_DS_TRIGGERS = '1'
$env:LARP_PROMPTS = 'auto'
if ($opt['fsr_fg_version'] -ne 'default') { $env:LARP_FSR_FG_VERSION = $opt['fsr_fg_version'] }
# Optional: uncomment to enable MFGUnlocker (DLSS FG on RTX 30-series) or HDR10 output:
# $env:LARP_MFG_UNLOCKER = '1'
# $env:LARP_HDR = '1'

$logs = Join-Path $here 'logs'
New-Item -ItemType Directory -Force $env:LARP_CACHE_DIR, $env:LARP_DATA_DIR, $logs | Out-Null
$log = Join-Path $logs 'play.log'
$history = Join-Path $logs 'run-history.md'
$run = Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz'
$mode = if ($SeriesS) { 'Series S' } else { 'Series X' }
Add-Content -LiteralPath $history "- $run | Render scheduling | $mode | workers=$CompileWorkers | HW RT=$HardwareRt | FG=off | IEEE mul=$IeeeMul | full sun shadows=$FullSunShadows | stock phase order=$StockPhaseOrder | started"
Set-Location $here
$args_ = @('run', "`"$title`"", '--execute')
if ($SeriesS) { $args_ += @('--console', 'series-s') }
if ($opt['stream_budget'] -ne 'default') { $args_ += @('--stream-budget', $opt['stream_budget']) }
$args_ += '--'
if (-not $Intro) { $args_ += '-skipToIIS' }
# LarpCity build line
$buildFile = Join-Path $here 'PERFORMANCE-BUILD.txt'
if (Test-Path -LiteralPath $buildFile) { Write-Host (Get-Content -LiteralPath $buildFile -TotalCount 1) }
Write-Host "game: $title, as an Xbox Series $(if ($SeriesS) { 'S' } else { 'X' })"
Write-Host "options.ini: $($opt['frame_rate']) frames a second, stream budget $($opt['stream_budget']), FSR frame generation version $($opt['fsr_fg_version'])"
Write-Host "log:  $log"
$p = Start-Process -FilePath (Join-Path $bin 'larp.exe') -ArgumentList $args_ -NoNewWindow -PassThru `
    -RedirectStandardOutput $log -RedirectStandardError "$log.err"
$null = $p.Handle
$runStamp = Get-Date -Format yyyyMMdd-HHmmss
Start-Process powershell.exe -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File',('"' + (Join-Path $bin 'log-memory.ps1') + '"'),'-GameProcessId',$p.Id -WindowStyle Hidden
$p.WaitForExit()
Get-Content "$log.err" | Add-Content $log
$shadowMode = if ($SeriesS -and !$FullSunShadows) { 'far-filter' } else { 'full-shadows' }
$phaseMode = if ($StockPhaseOrder) { 'stock-order' } else { 'heavy-first' }
$archive = 'play-{0}-{1}-{2}-{3}.log' -f $runStamp, $shadowMode, $phaseMode, $p.Id
Copy-Item -LiteralPath $log -Destination (Join-Path $logs $archive)
Remove-Item -LiteralPath "$log.err"
Add-Content -LiteralPath $history "- $run | Render scheduling | exit $($p.ExitCode)"
Write-Host "exit $($p.ExitCode)"
exit $p.ExitCode
