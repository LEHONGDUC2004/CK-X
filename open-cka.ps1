param([switch]$NoOpen)
$ErrorActionPreference='Stop'
Set-Location -LiteralPath $PSScriptRoot
$env:DOCKER_CONTEXT='desktop-linux'
$ErrorActionPreference="Continue"
docker info --format '{{.ServerVersion}}' 2>$null
$ErrorActionPreference="Stop"
if($LASTEXITCODE){docker desktop start --timeout 180}
if($LASTEXITCODE){throw 'Start Docker Desktop first.'}
docker compose up -d --no-build --pull never --no-recreate
if($LASTEXITCODE){throw 'Check Docker Desktop and CK-X images.'}
$url='http://127.0.0.1:30080/'
for($i=0;$i -lt 90;$i++){
  try {
    $null=Invoke-RestMethod ($url+'facilitator/api/v1/assements/') -TimeoutSec 4
    if(!$NoOpen){Start-Process -FilePath $url -WindowStyle Normal}
    return
  }catch{Start-Sleep -Seconds 2}
}
docker compose ps
throw 'CK-X is still starting. Check docker compose logs.'
