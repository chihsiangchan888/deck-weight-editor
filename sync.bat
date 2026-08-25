@echo off
REM Launcher only. All work happens in sync.ps1 (cmd.exe cannot read UTF-8 Chinese).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync.ps1"
echo.
pause
