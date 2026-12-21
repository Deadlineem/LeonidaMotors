@echo off
rem Uninstalls AUTOVice and Odometro. Purchases and mileage are kept.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0desinstalar.ps1" -Idioma en %*
echo.
pause
