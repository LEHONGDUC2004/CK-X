$ErrorActionPreference="Stop"
Set-Location -LiteralPath $PSScriptRoot
if(Test-Path '.state/progress.json'){
  $progress=Get-Content '.state/progress.json' -Raw -Encoding UTF8 | ConvertFrom-Json
  if($progress.exam){throw 'Please submit your active exam before stopping KubeLab.'}
}
if(Test-Path '.state/server.pid'){
  $number=[int](Get-Content '.state/server.pid' -Raw)
  $server=Get-CimInstance Win32_Process -Filter "ProcessId=$number"
  $listener=Get-NetTCPConnection -State Listen -LocalAddress 127.0.0.1 -LocalPort 8871 -ErrorAction SilentlyContinue
  if ($server.Name -eq 'node.exe' -and $server.CommandLine -match 'node.exe"? server.mjs' -and $listener.OwningProcess -eq $number) { Stop-Process -Id $number }
}
$containers=docker.exe --context desktop-linux ps --filter "label=cka.lab=local" --format '{{.Names}}'
foreach ($name in @('cka-mock','cka-study','cka-drills','cka-control')){
  if ($containers -contains $name) {docker.exe --context desktop-linux stop $name}
}
$multi=docker.exe --context desktop-linux ps --filter "label=cka.kadm=local" --format '{{.Names}}'
foreach ($name in @('kadm-w2','kadm-w1','kadm-cp')){
  if ($multi -contains $name) {docker.exe --context desktop-linux stop $name}
}
Write-Host 'KubeLab paused. Open Mo CKA Lab.cmd to resume.'
