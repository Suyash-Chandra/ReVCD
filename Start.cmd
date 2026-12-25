@echo off
setlocal
title ReVCD - Windows
set "CONVERTER=%~dp0Converter.ps1"
set "LOG=%TEMP%\ReVCD-%RANDOM%.log"
echo Starting ReVCD...
echo Startup log: "%LOG%"
if not exist "%CONVERTER%" goto missing
powershell.exe -NoProfile -STA -Command "try { $ErrorActionPreference='Stop'; $code=Get-Content -LiteralPath $env:CONVERTER -Raw; & ([scriptblock]::Create($code)) } catch { [Console]::Error.WriteLine(($_ | Out-String)); exit 1 }" 2>"%LOG%"
if errorlevel 1 echo Startup or conversion failed.
if exist "%LOG%" type "%LOG%"
goto done
:missing
echo Missing Converter.ps1>"%LOG%"
echo Extract ALL files from the ZIP first. Converter.ps1 is missing.
:done
echo Press any key to close.
pause >nul
