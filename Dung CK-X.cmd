@echo off
cd /d "%~dp0"
set DOCKER_CONTEXT=desktop-linux
echo End the exam in CK-X before stopping. Reports will be kept.
choice /M "Stop CK-X"
if errorlevel 2 exit /b
docker compose stop
if errorlevel 1 pause
