param([switch]$CheckOnly)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$env:DOCKER_CONTEXT='desktop-linux'
foreach ($tool in 'docker.exe','node.exe','npm.cmd') {
    if (!(Get-Command $tool -ErrorAction SilentlyContinue)) { throw "Missing $tool. Install Node.js LTS and Docker Desktop first." }
}
$ErrorActionPreference='Continue'
docker.exe info --format '{{.ServerVersion}}' 2>$null
$ErrorActionPreference='Stop'
if ($LASTEXITCODE) { docker.exe desktop start --timeout 180 }
if ($LASTEXITCODE) { throw 'Start Docker Desktop first.' }
$images = docker.exe compose config --images
if ($LASTEXITCODE) { throw 'Cannot read CK-X compose project.' }
$installed = docker.exe image ls --format '{{.Repository}}:{{.Tag}}'
if ($images | Where-Object { $installed -notcontains $_ }) {
    Write-Host 'First run: building CK-X. This may take several minutes.'
    docker.exe compose build webapp facilitator remote-desktop remote-terminal jumphost resetter nginx k8s-api-server
    if ($LASTEXITCODE) {throw 'CK-X build failed.'}
    docker.exe compose pull redis registry-cache registry-cache-k8s
    if ($LASTEXITCODE) {throw 'Could not download CK-X dependencies.'}
}
& "$PSScriptRoot\open-cka.ps1" -NoOpen
$lab = Join-Path $PSScriptRoot 'kubelab'
$state = Join-Path $lab '.state'
# A previous installation can keep its running sessions. Only use its keys
# when both loopback listeners match its recorded local server processes.
function Get-LabKey([int]$port,[string]$pidName,[string]$keyName) {
    $listener = Get-NetTCPConnection -LocalAddress 127.0.0.1 -LocalPort $port -State Listen -ErrorAction Stop
    foreach ($folder in @($state, "$PSScriptRoot\..\cka-practice\.state")) {
        if (!(Test-Path -LiteralPath "$folder\$pidName")) { continue }
        $saved = [int](Get-Content -LiteralPath "$folder\$pidName" -Raw)
        if ($listener.OwningProcess -ne $saved) { continue }
        if ((Get-Process -Id $saved).ProcessName -ne 'node') { continue }
        $secret = (Get-Content -LiteralPath "$folder\$keyName" -Raw).Trim()
        if ($secret -cmatch '^[a-f0-9]{64}$') {return $secret}
    }
    throw "Another application owns port $port. Close it and retry."
}
if (!(Get-NetTCPConnection -LocalAddress 127.0.0.1 -LocalPort 8871 -State Listen -ErrorAction SilentlyContinue)) {
    & "$lab\launch.ps1" -NoOpen
}
if (!(Get-NetTCPConnection -LocalAddress 127.0.0.1 -LocalPort 8873 -State Listen -ErrorAction SilentlyContinue)) {
    & "$lab\rescue.ps1" -NoOpen
}
$main = Get-LabKey 8871 'server.pid' 'key'
$rescue = Get-LabKey 8873 'rescue-server.pid' 'rescue-key'
if ($CheckOnly) {
    $session = New-Object Microsoft.PowerShell.Commands.WebRequestSession
    foreach ($port in 8871,8873) {
        $url = "http://127.0.0.1:$port"
        $token = if ($port -eq 8871) {$main} else {$rescue}
        $null = Invoke-RestMethod -Uri "$url/login" -Method Post -Headers @{Origin=$url} -ContentType 'application/json' -Body (@{key=$token} | ConvertTo-Json -Compress) -WebSession $session
        $status = Invoke-RestMethod -Uri "$url/state" -WebSession $session
        Write-Host "KubeLab $port : $($status.status)"
    }
    return
}
Start-Process -FilePath ("http://127.0.0.1:8871/drills#"+$main+"/"+$rescue) -WindowStyle Normal
