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

$OutputDirectory = [IO.Path]::GetFullPath($OutputDirectory)
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
$stage = Join-Path $OutputDirectory 'msi-stage'
$configStage = Join-Path $stage 'config'
New-Item -ItemType Directory -Force -Path $configStage | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'AdityaOS.Setup.ps1') $stage -Force
Copy-Item (Join-Path $root 'config\privacy.json') $configStage -Force
Copy-Item (Join-Path $root 'config\security.json') $configStage -Force

& $iscc.Source "/DRepoRoot=$root" $iss
if ($LASTEXITCODE -ne 0) { throw "Inno Setup failed with exit code $LASTEXITCODE." }

& $wix.Source build $wxs "-dSetupPayload=$stage" -o (Join-Path $OutputDirectory 'AdityaOS-Setup.msi')
if ($LASTEXITCODE -ne 0) { throw "WiX Toolset failed with exit code $LASTEXITCODE." }

$expected = @('AdityaOS-Setup.exe','AdityaOS-Setup.msi')
foreach ($name in $expected) {
    $path = Join-Path $OutputDirectory $name
    if (-not (Test-Path -LiteralPath $path) -or (Get-Item -LiteralPath $path).Length -lt 10000) {
        throw "Expected installer output is missing or unexpectedly small: $path"
    }
    Get-FileHash -LiteralPath $path -Algorithm SHA256 | Format-List
}
Write-Host "Built both AdityaOS installer packages in $OutputDirectory."
