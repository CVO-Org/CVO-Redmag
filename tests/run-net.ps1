[CmdletBinding()]
param([Parameter(Mandatory)][string]$SteamApps, [int]$Port = 23820)
$ErrorActionPreference = 'Stop'
$game = Join-Path $SteamApps 'common\Arma 3'
$server = Join-Path $game 'arma3server_x64.exe'
$client = Join-Path $game 'arma3_x64.exe'
$workshop = Join-Path $SteamApps 'workshop\content\107410'
$build = Join-Path (Split-Path -Parent $PSScriptRoot) '.hemttout\build'
$mods = @((Join-Path $workshop '450814997'),(Join-Path $workshop '463939057'),$build)
foreach ($path in @($server,$client) + $mods) {
    if (!(Test-Path -LiteralPath $path)) { throw "Missing dependency $path" }
}
if (Get-Process -Name arma3_x64 -ErrorAction SilentlyContinue) {
    throw 'Close the running Arma 3 client before starting the network test.'
}
$run = 'RedmagNet' + [guid]::NewGuid().ToString('N')
$stage = Join-Path $env:TEMP $run
$mission = Join-Path $game "MPMissions\$run.VR"
$cfg = Join-Path $stage 'server.cfg'
New-Item -ItemType Directory -Path $stage | Out-Null
Write-Host "Logs in $stage"
$secret = [guid]::NewGuid().ToString('N')
Set-Content -LiteralPath $cfg -Encoding ascii -Value @"
hostname="Redmag local regression";
password="$secret";
maxPlayers=3;
reportingIP="";
steamProtocolMaxDataSize=1024;
loopback=1;
persistent=1;
BattlEye=0;
headlessClients[]={"127.0.0.1"};
localClient[]={"127.0.0.1"};
class Missions {class Test {template="$run.VR";difficulty="Regular";};};
"@
if (Test-Path -LiteralPath $mission) { throw "Mission path in use $mission" }
$processes = @()
try {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'm4.VR') -Destination $mission -Recurse
    foreach ($name in 'Server','Headless','Player') {
        $profile = Join-Path $stage $name
        New-Item -ItemType Directory -Path $profile | Out-Null
        $argsList = @("-name=$name",'"-profiles='+$profile+'"','"-mod='+($mods -join ';')+'"','-noSound')
        if ($name -eq 'Server') {
            $argsList += @('-autoInit','-ip=127.0.0.1',"-port=$Port",'"-config='+$cfg+'"')
        } else {
            $argsList += @('-noLauncher','-skipIntro','-noSplash','-window','-connect=127.0.0.1',"-port=$Port","-password=$secret")
        }
        if ($name -eq 'Headless') { $argsList += '-client' }
        $exe = if ($name -ne 'Player') { $server } else { $client }
        $style = if ($name -ne 'Player') { 'Hidden' } else { 'Normal' }
        $processes += Start-Process -FilePath $exe -WorkingDirectory $game -ArgumentList $argsList -WindowStyle $style -PassThru
        if ($name -eq 'Server') { Start-Sleep -Seconds 25 }
    }
    Write-Host 'In the VR lobby, select the rifleman and press OK.'
    $player = $processes[-1]
    $deadline = [datetime]::UtcNow.AddSeconds(120)
    do {
        Start-Sleep -Seconds 2
        $report = Get-ChildItem -LiteralPath (Join-Path $stage 'Server') -Filter '*.rpt' | Select-Object -First 1
        if ($report -and !$player.HasExited -and (Select-String -Path $report.FullName -Pattern 'M4NET disconnect now' -Quiet)) {
            $player.Kill()
            $player.WaitForExit()
        }
        if ($report -and (Select-String -Path $report.FullName -Pattern 'M4NET DONE|M4NET FAIL|Cannot load mission|find mission template|slot will be ignored' -Quiet)) { break }
    } while ([datetime]::UtcNow -lt $deadline)
    $logs = Get-ChildItem -LiteralPath $stage -Recurse -Filter '*.rpt'
    $results = $logs | Select-String 'M4NET|Error in expression|slot will be ignored|Cannot load mission|find mission template'
    $results | ForEach-Object Line
    $expected = @(
        'M4NET PASS server withdrawal',
        'M4NET PASS replicated stock and inventory',
        'M4NET PASS return',
        'M4NET disconnect now',
        'M4NET PASS disconnect released stock',
        'M4NET DONE'
    )
    $missing = @($expected | Where-Object { !($results.Line -match $_) })
    if ($missing.Count -or ($results.Line -match 'Error in expression|M4NET FAIL')) {
        if ($missing.Count) { Write-Warning "Missing results $($missing -join ', ')" }
        throw "Incomplete network regression. See $stage"
    }
} finally {
    foreach ($proc in $processes) {
        if (!$proc.HasExited) { $proc.Kill(); $proc.WaitForExit() }
    }
    if (Test-Path -LiteralPath $mission) { Remove-Item -LiteralPath $mission -Recurse -Force }
}
