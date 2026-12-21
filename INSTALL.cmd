@echo off
rem Installs AUTOVice and Odometro (English, miles). Close the game first.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalar.ps1" -Idioma en %*
echo.
pause
