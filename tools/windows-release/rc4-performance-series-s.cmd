@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\launch-performance.ps1" -SeriesS %*
pause
