[CmdletBinding()]
param([string]$RepositoryRoot = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Stop'
$configFiles = @('config/adityaos.json','config/security.json','config/privacy.json','config/gaming.json','packages/developer.json')
foreach ($relativePath in $configFiles) {
    $path = Join-Path $RepositoryRoot $relativePath
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing configuration: $relativePath" }
    try { Get-Content -LiteralPath $path -Raw | ConvertFrom-Json | Out-Null }
    catch { throw "Invalid JSON in $relativePath. $($_.Exception.Message)" }
}
$gaming = Get-Content (Join-Path $RepositoryRoot 'config/gaming.json') -Raw | ConvertFrom-Json
if (-not $gaming.preserveGameMode -or -not $gaming.preserveGraphicsDriverServices -or -not $gaming.allTweaksMustBeReversible -or $gaming.disableVbs -or $gaming.disableHvcI -or $gaming.disableExploitProtection) {
    throw 'Gaming configuration violates AdityaOS safety requirements.'
}
$security = Get-Content (Join-Path $RepositoryRoot 'config/security.json') -Raw | ConvertFrom-Json
if (-not $security.preserveSecureBootCompatibility -or -not $security.preserveTpmRequirements -or $security.disableSecurityMitigations -or $security.removeDefender -or $security.removeFirewall -or $security.bypassActivation) {
    throw 'Security configuration violates AdityaOS safety requirements.'
}
Write-Host 'AdityaOS configuration validation passed.' -ForegroundColor Green
