[CmdletBinding()]
param([string]$OutputDirectory = (Join-Path (Split-Path -Parent $PSScriptRoot) 'dist'))
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$iss = Join-Path $PSScriptRoot 'AdityaOS-Setup.iss'
$wxs = Join-Path $PSScriptRoot 'AdityaOS.Setup.wxs'
$iscc = Get-Command 'ISCC.exe' -ErrorAction SilentlyContinue
$wix = Get-Command 'wix.exe' -ErrorAction SilentlyContinue
if (-not $iscc) { throw 'Inno Setup 6 (ISCC.exe) is required to build the EXE package.' }
if (-not $wix) { throw 'WiX Toolset v4 (wix.exe) is required to build the MSI package.' }
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
Push-Location $root
try {
    & $iscc.Source $iss
    if ($LASTEXITCODE -ne 0) { throw "Inno Setup failed with exit code $LASTEXITCODE." }
    $stage = Join-Path $OutputDirectory 'msi-stage'
    New-Item -ItemType Directory -Force -Path $stage | Out-Null
    Copy-Item (Join-Path $PSScriptRoot 'AdityaOS.Setup.ps1') $stage
    Copy-Item (Join-Path $root 'config\privacy.json') $stage
    Copy-Item (Join-Path $root 'config\security.json') $stage
    Push-Location $stage
    try {
        & $wix.Source build $wxs -o (Join-Path $OutputDirectory 'AdityaOS-Setup.msi')
        if ($LASTEXITCODE -ne 0) { throw "WiX failed with exit code $LASTEXITCODE." }
    } finally { Pop-Location }
} finally { Pop-Location }
Write-Host "Built EXE and MSI in $OutputDirectory. Both install the same setup payload." -ForegroundColor Green
