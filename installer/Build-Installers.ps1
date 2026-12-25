[CmdletBinding()]
param([string]$OutputDirectory = (Join-Path (Split-Path -Parent $PSScriptRoot) 'dist'))
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$iss = Join-Path $PSScriptRoot 'AdityaOS-Setup.iss'
$wxs = Join-Path $PSScriptRoot 'AdityaOS.Setup.wxs'
$isccCommand = Get-Command 'ISCC.exe' -ErrorAction SilentlyContinue
$isccPath = if ($isccCommand) { $isccCommand.Source } else { $null }
if (-not $isccPath) {
    $candidates = @(
        (Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6\ISCC.exe'),
        (Join-Path $env:ProgramFiles 'Inno Setup 6\ISCC.exe')
    )
    $isccPath = $candidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
}
$wix = Get-Command 'wix.exe' -ErrorAction SilentlyContinue
$cl = Get-Command 'cl.exe' -ErrorAction SilentlyContinue
$rc = Get-Command 'rc.exe' -ErrorAction SilentlyContinue
$link = Get-Command 'link.exe' -ErrorAction SilentlyContinue
if (-not $isccPath) { throw 'Inno Setup 6 (ISCC.exe) is required.' }
if (-not $wix) { throw 'WiX Toolset v4 (wix.exe) is required.' }
if (-not $cl -or -not $rc -or -not $link) { throw 'Visual Studio C++ Build Tools and Windows SDK are required.' }

$OutputDirectory = [IO.Path]::GetFullPath($OutputDirectory)
$payload = Join-Path $OutputDirectory 'payload'
$configPayload = Join-Path $payload 'config'
New-Item -ItemType Directory -Force -Path $configPayload | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'AdityaOS.Setup.ps1') $payload -Force
foreach ($configName in @('privacy.json','security.json','gaming.json')) {
    Copy-Item (Join-Path $root "config\$configName") $configPayload -Force
}

$resource = Join-Path $payload 'AdityaOSLauncher.res'
$launcher = Join-Path $payload 'AdityaOSLauncher.exe'
$muiDirectory = Join-Path $payload 'en-US'
New-Item -ItemType Directory -Force -Path $muiDirectory | Out-Null
$muiFile = Join-Path $muiDirectory 'AdityaOSLauncher.exe.mui'
& $rc.Source /nologo /fo $resource (Join-Path $root 'native\AdityaOSLauncher.rc')
if ($LASTEXITCODE -ne 0) { throw "Windows resource compiler failed with exit code $LASTEXITCODE." }
Push-Location $root
try {
    & $cl.Source /nologo /O2 /EHsc /DUNICODE /D_UNICODE "/Fo$payload\" (Join-Path $root 'native\AdityaOSLauncher.cpp') $resource /link /SUBSYSTEM:WINDOWS user32.lib "/OUT:$launcher"
    if ($LASTEXITCODE -ne 0) { throw "MSVC compilation failed with exit code $LASTEXITCODE." }
} finally { Pop-Location }

& $link.Source /nologo /dll /noentry /machine:x64 "/out:$muiFile" $resource
if ($LASTEXITCODE -ne 0) { throw "MUI resource compilation failed with exit code $LASTEXITCODE." }

& $isccPath "/DRepoRoot=$root" "/DOutputDirectory=$OutputDirectory" $iss
if ($LASTEXITCODE -ne 0) { throw "Inno Setup failed with exit code $LASTEXITCODE." }
& $wix.Source build $wxs -d "SetupPayload=$payload" -o (Join-Path $OutputDirectory 'AdityaOS-Setup.msi')
if ($LASTEXITCODE -ne 0) { throw "WiX Toolset failed with exit code $LASTEXITCODE." }

if (-not (Test-Path -LiteralPath $muiFile) -or (Get-Item -LiteralPath $muiFile).Length -lt 1024) { throw 'The compiled AdityaOSLauncher.exe.mui resource is missing.' }
foreach ($name in @('AdityaOS-Setup.exe','AdityaOS-Setup.msi')) {
    $path = Join-Path $OutputDirectory $name
    if (-not (Test-Path -LiteralPath $path) -or (Get-Item -LiteralPath $path).Length -lt 10000) {
        throw "Expected installer output is missing or unexpectedly small: $path"
    }
    Get-FileHash -LiteralPath $path -Algorithm SHA256 | Format-List
}
Write-Host "Built both installer packages in $OutputDirectory."
