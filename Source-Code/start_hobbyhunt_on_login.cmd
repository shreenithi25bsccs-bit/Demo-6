@echo off
setlocal

set "PROJECT_DIR=%~dp0"
set "FLUTTER_BAT=C:\flutter\bin\flutter.bat"

if not exist "%FLUTTER_BAT%" exit /b 1

powershell.exe -NoProfile -Command "if (Get-NetTCPConnection -LocalPort 8090 -State Listen -ErrorAction SilentlyContinue) { exit 0 } else { exit 1 }"
if %ERRORLEVEL% EQU 0 exit /b 0

cd /d "%PROJECT_DIR%"
start "" /min "%FLUTTER_BAT%" run -d web-server --release --web-hostname 127.0.0.1 --web-port 8090
