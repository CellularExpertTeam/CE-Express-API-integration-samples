@echo off
rem Starts a local web server for the CE Express API samples and opens them in the browser (close the window to stop).
rem Optional: CLICK_ME_TO_START.bat -Port 8090
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0serve.ps1" %*
if errorlevel 1 pause
