[CmdletBinding()]
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$configPath = Join-Path $root 'config'
$config = Get-Content (Join-Path $configPath 'privacy.json') -Raw | ConvertFrom-Json
$security = Get-Content (Join-Path $configPath 'security.json') -Raw | ConvertFrom-Json
if (-not $security.preserveSecureBootCompatibility -or -not $security.preserveTpmRequirements -or $security.bypassActivation) {
    throw 'AdityaOS safety checks failed. No changes were made.'
}
Write-Host 'AdityaOS Setup' -ForegroundColor Cyan
Write-Host 'This setup applies only reversible, per-user preferences.'
if (-not $Apply) {
    Write-Host 'Preview complete. Run with -Apply to make the configured changes.'
    exit 0
}
$backupDir = Join-Path $env:LOCALAPPDATA 'AdityaOS\Backup'
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
$changes = @(
    @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo'; Name='Enabled'; Value=0; Enabled=[bool]$config.disableAdvertisingId },
    @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SubscribedContent-338393Enabled'; Value=0; Enabled=[bool]$config.disableConsumerSuggestions }
)
$backup = @()
foreach ($change in $changes) {
    if (-not $change.Enabled) { continue }
    $exists = Test-Path $change.Path
    $old = $null
    if ($exists) { $old = Get-ItemPropertyValue -Path $change.Path -Name $change.Name -ErrorAction SilentlyContinue }
    $backup += [pscustomobject]@{ Path=$change.Path; Name=$change.Name; Existed=($null -ne $old); OldValue=$old }
    New-Item -Path $change.Path -Force | Out-Null
    Set-ItemProperty -Path $change.Path -Name $change.Name -Type DWord -Value $change.Value
}
$backup | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $backupDir 'registry-backup.json') -Encoding utf8
Write-Host 'AdityaOS user preferences applied. Windows security and activation were not changed.' -ForegroundColor Green
Write-Host "Backup: $backupDir"
