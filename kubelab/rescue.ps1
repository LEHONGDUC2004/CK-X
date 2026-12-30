param([switch]$NoOpen)
$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot
$Url='http://127.0.0.1:8873/'
$Node=(Get-Command node.exe).Source
if (-not (Test-Path -LiteralPath '.state')) {New-Item -ItemType Directory -Path '.state' | Out-Null}
function Test-LabOnline {
    try {return (Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 2).Content.Contains('KubeLab') } catch {return $false}
}
if (-not (Test-Path 'node_modules/ws/package.json')) {
    npm.cmd ci --omit=dev --ignore-scripts --no-audit --no-fund
    if ($LASTEXITCODE -ne 0) {throw 'Please install Node.js and check your network.'}
}
$ErrorActionPreference='Continue'
docker.exe --context desktop-linux info --format '{{.ServerVersion}}' 2>$null
$ErrorActionPreference='Stop'
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Starting Docker Desktop...'
    docker.exe desktop start --timeout 160
    if ($LASTEXITCODE -ne 0) {throw 'Open Docker Desktop and try again.'}
}
if (-not (Test-LabOnline)) {
    $app=Start-Process -FilePath $Node -ArgumentList 'rescue-server.mjs' -WorkingDirectory $PSScriptRoot -WindowStyle Hidden -RedirectStandardOutput "$PSScriptRoot\.state\rescue-server.log" -RedirectStandardError "$PSScriptRoot\.state\rescue-errors.log" -PassThru
    for($i=0;$i -lt 20;$i++){
        Start-Sleep -Milliseconds 400
        if($app.HasExited){throw 'Could not start KubeLab. Check .state/rescue-errors.log and port 8873.'}
        if((Test-Path -LiteralPath '.state/rescue-key') -and (Test-LabOnline)){break}
    }
    if(-not (Test-LabOnline)){throw 'KubeLab did not start.'}
    Set-Content -LiteralPath '.state/rescue-server.pid' -Value $app.Id
}
$key=(Get-Content -LiteralPath '.state/rescue-key' -Raw).Trim()
if($key -notmatch '^[a-f0-9]{64}$'){throw 'Missing local session key.'}
if(!$NoOpen){Start-Process -FilePath ($Url+'#'+$key) -WindowStyle Normal}
