@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0launch.ps1" -Kubeadm
if errorlevel 1 pause
