@echo off
setlocal
set "SCRIPT=%~dp0AdityaOS.Setup.ps1"
if not exist "%SCRIPT%" (
  echo AdityaOS Setup script was not found.
  exit /b 2
)
if "%~1"=="" (
  powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "%SCRIPT%" -Gui
) else (
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" %*
)
exit /b %ERRORLEVEL%
