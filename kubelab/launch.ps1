param([switch]$NoOpen,[switch]$Kubeadm,[switch]$Roadmap,[switch]$Drills)
$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot
$Url='http://127.0.0.1:8871/'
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
function Ensure-GoogleDriveMounted {
    if (-not (Test-Path -LiteralPath '.state/video-root.txt')) { return }
    $vidRoot = (Get-Content -LiteralPath '.state/video-root.txt' -Raw).Trim()
    if ($vidRoot -notmatch '^([A-Za-z]:)') { return }
    $drive = $Matches[1] + '\'
    if (Test-Path -LiteralPath $drive) { return }
    if (-not (Get-Process -Name 'GoogleDriveFS' -ErrorAction SilentlyContinue)) {
        $gd = Get-ChildItem 'C:\Program Files\Google\Drive File Stream','C:\Program Files (x86)\Google\Drive File Stream' -Recurse -Filter 'GoogleDriveFS.exe' -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1 -ExpandProperty FullName
        if ($gd) {
            Write-Host 'Starting Google Drive for Desktop...'
            Start-Process -FilePath $gd
        }
    }
    for ($i = 0; $i -lt 30; $i++) {
        if (Test-Path -LiteralPath $drive) { break }
        Start-Sleep -Milliseconds 500
    }
}
Ensure-GoogleDriveMounted
docker.exe --context desktop-linux info --format '{{.ServerVersion}}' 2>$null
$ErrorActionPreference='Stop'
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Starting Docker Desktop...'
    docker.exe desktop start --timeout 160
    if ($LASTEXITCODE -ne 0) {throw 'Open Docker Desktop and try again.'}
}
if (-not (Test-LabOnline)) {
    $app=Start-Process -FilePath $Node -ArgumentList 'server.mjs' -WorkingDirectory $PSScriptRoot -WindowStyle Hidden -RedirectStandardOutput "$PSScriptRoot\.state\server.log" -RedirectStandardError "$PSScriptRoot\.state\errors.log" -PassThru
    for($i=0;$i -lt 20;$i++){
        Start-Sleep -Milliseconds 400
        if($app.HasExited){throw 'Could not start KubeLab. Check .state/errors.log and port 8871.'}
        if((Test-Path -LiteralPath '.state/key') -and (Test-LabOnline)){break}
    }
    if(-not (Test-LabOnline)){throw 'KubeLab did not start.'}
    Set-Content -LiteralPath '.state/server.pid' -Value $app.Id
}
$key=(Get-Content -LiteralPath '.state/key' -Raw).Trim()
if($key -notmatch '^[a-f0-9]{64}$'){throw 'Missing local session key.'}
if($Kubeadm){$Url+='kubeadm'}
if($Drills){$Url+='drills'}
if($Roadmap){$key+='/lo-trinh'}
if(!$NoOpen){Start-Process -FilePath ($Url+'#'+$key) -WindowStyle Normal}
