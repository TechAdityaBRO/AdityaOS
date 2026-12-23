[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$WindowsIsoPath,
    [Parameter(Mandatory)][string]$OutputDirectory,
    [string]$RepositoryRoot = (Split-Path -Parent $PSScriptRoot)
)
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Image preflight must run on Windows.' }
if (-not (Test-Path -LiteralPath $WindowsIsoPath -PathType Leaf)) { throw "Windows ISO not found: $WindowsIsoPath" }
if (-not (Test-Path -LiteralPath $RepositoryRoot -PathType Container)) { throw "Repository root not found: $RepositoryRoot" }
& (Join-Path $PSScriptRoot 'Test-Configuration.ps1') -RepositoryRoot $RepositoryRoot
foreach ($name in @('dism.exe','Mount-DiskImage','Get-FileHash')) {
    if (-not (Get-Command $name -ErrorAction SilentlyContinue)) { throw "Required command unavailable: $name" }
}
$adkRoots = @(
    (Join-Path ${env:ProgramFiles(x86)} 'Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg\oscdimg.exe'),
    (Join-Path $env:ProgramFiles 'Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg\oscdimg.exe')
)
$oscdimg = $adkRoots | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $oscdimg) { throw 'Windows ADK oscdimg.exe not found. Install ADK Deployment Tools.' }
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
$manifest = [ordered]@{
    product='AdityaOS'; status='preflight-only'
    sourceIso=[IO.Path]::GetFileName($WindowsIsoPath)
    sourceIsoSha256=(Get-FileHash -LiteralPath $WindowsIsoPath -Algorithm SHA256).Hash
    oscdimg=$oscdimg; buildHost=$env:COMPUTERNAME
    buildTimeUtc=[DateTime]::UtcNow.ToString('o')
    note='Preflight completed. No Windows image was modified.'
}
$manifestPath = Join-Path $OutputDirectory 'adityaos-build-manifest.json'
$manifest | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $manifestPath -Encoding utf8
Get-FileHash -LiteralPath $manifestPath -Algorithm SHA256 | Select-Object Algorithm,Hash,Path | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $OutputDirectory 'SHA256-manifest.json') -Encoding utf8
Write-Host "AdityaOS preflight passed. No Windows image was modified." -ForegroundColor Green
