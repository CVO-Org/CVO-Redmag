# Run the disposable inventory regression against the local HEMTT build.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$SteamApps,
    [string]$Workshop = (Join-Path $SteamApps 'workshop\content\107410'),
    [int]$TimeoutSeconds = 240
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$game = Join-Path $SteamApps 'common\Arma 3\arma3_x64.exe'
$cba = Join-Path $Workshop '450814997'
$ace = Join-Path $Workshop '463939057'
$build = Join-Path $root '.hemttout\build'
foreach ($path in @($game,$cba,$ace)) {
    if (!(Test-Path -LiteralPath $path)) { throw "Missing dependency $path" }
}
if (Get-Process -Name arma3_x64 -ErrorAction SilentlyContinue) {
    throw 'Close the running Arma 3 client before starting AutoTest.'
}
Push-Location $root
try {
    hemtt build
    if ($LASTEXITCODE -ne 0) { throw 'HEMTT build failed' }
} finally { Pop-Location }

# Keep logs separate from previous runs and avoid spaces in the AutoTest path.
$stage = Join-Path $env:TEMP ('RedmagVR-' + [guid]::NewGuid().ToString('N'))
$profile = Join-Path $stage 'profile'
$cfg = Join-Path $stage 'm4.cfg'
New-Item -ItemType Directory -Path $profile -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'm3.VR') -Destination $stage -Recurse
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'm2_retention.sqf') -Destination (Join-Path $stage 'm3.VR')
Set-Content -LiteralPath $cfg -Encoding ascii -Value ('class TestMissions {class M3 {campaign="";mission="' + $stage + '\m3.VR";};};')
Write-Host "Test files and profile in $stage"
$arguments = @(
    '-noLauncher','-noSplash','-skipIntro','-world=empty',
    ('"-mod=' + $cba + ';' + $ace + ';' + $build + '"'),
    '-window','-noPause','-noSound','-name=RedmagVR',
    ('"-profiles=' + $profile + '"'),('"-autotest=' + $cfg + '"')
)
$client = Start-Process -FilePath $game -ArgumentList $arguments -WindowStyle Hidden -PassThru
if (!$client.WaitForExit($TimeoutSeconds * 1000)) {
    throw "AutoTest timeout. Check process $($client.Id) and $profile"
}
$report = Get-ChildItem -LiteralPath $profile -Filter '*.rpt' | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (!$report) { throw "Arma exited with code $($client.ExitCode) without writing a report in $profile" }
$log = Get-Content -LiteralPath $report.FullName
$log | Select-String 'M2 PASS|M2 FAIL|M3 FAIL|M3 DONE|M3 TIMEOUT|Error in expression|Cannot open AutoTest|M6 coverage'
$required = @(
    'M2 PASS',
    'M3 DONE failures \[\]',
    'M3 PASS M4 mixed refill',
    'M3 PASS M5 two-can link debits exact stock',
    'M3 PASS M6 vanilla infantry coverage',
    'M3 PASS M6 limited Arsenal respects virtual cargo'
)
$missing = @($required | Where-Object { !($log -match $_) })
if ($missing.Count) { Write-Warning "Missing completion markers $($missing -join ', ')" }
if ($client.ExitCode -ne 0 -or $missing.Count -or ($log -match 'M2 FAIL|M3 FAIL|M3 TIMEOUT|Error in expression|Cannot open AutoTest')) {
    throw "VR regression incomplete or failed. See $($report.FullName)"
}
Write-Host "Passed $(($log -match 'M3 PASS').Count) checks."
