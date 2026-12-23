@echo off
setlocal
set "SCRIPT=%~dp0AdityaOS.Setup.ps1"
if not exist "%SCRIPT%" (
  echo AdityaOS Setup script was not found.
  exit /b 2
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" %*
exit /b %ERRORLEVEL%
