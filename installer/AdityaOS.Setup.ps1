[CmdletBinding()]
param([switch]$Apply, [switch]$Restore)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$configPath = Join-Path $root 'config'
$backupDir = Join-Path $env:LOCALAPPDATA 'AdityaOS\Backup'
$backupFile = Join-Path $backupDir 'registry-backup.json'
if ($Restore) {
    if (-not (Test-Path -LiteralPath $backupFile)) { throw 'No AdityaOS backup was found.' }
    $entries = Get-Content -LiteralPath $backupFile -Raw | ConvertFrom-Json
    foreach ($entry in $entries) {
        if ($entry.Existed) {
            New-Item -Path $entry.Path -Force | Out-Null
            New-ItemProperty -Path $entry.Path -Name $entry.Name -PropertyType DWord -Value ([int]$entry.OldValue) -Force | Out-Null
        } else {
            Remove-ItemProperty -Path $entry.Path -Name $entry.Name -ErrorAction SilentlyContinue
        }
    }
    Write-Host 'Previous user preferences restored.' -ForegroundColor Green
    exit 0
}
$config = Get-Content (Join-Path $configPath 'privacy.json') -Raw | ConvertFrom-Json
$security = Get-Content (Join-Path $configPath 'security.json') -Raw | ConvertFrom-Json
if (-not $security.preserveSecureBootCompatibility -or -not $security.preserveTpmRequirements -or $security.bypassActivation) {
    throw 'AdityaOS safety checks failed. No changes were made.'
}
Write-Host 'AdityaOS Setup' -ForegroundColor Cyan
Write-Host 'This setup applies only reversible, per-user preferences.'
if (-not $Apply) {
    Write-Host 'Preview: AdityaOS will change only the configured per-user privacy preferences.'
    $answer = Read-Host 'Apply these changes now? [y/N]'
    if ($answer -notmatch '^(y|yes)
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
$changes = @(
    @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo'; Name='Enabled'; Value=0; Enabled=[bool]$config.disableAdvertisingId },
    @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SubscribedContent-338393Enabled'; Value=0; Enabled=[bool]$config.disableConsumerSuggestions }
)
$backup = @()
foreach ($change in $changes) {
    if (-not $change.Enabled) { continue }
    $old = $null
    if (Test-Path $change.Path) { $old = Get-ItemPropertyValue -Path $change.Path -Name $change.Name -ErrorAction SilentlyContinue }
    $backup += [pscustomobject]@{ Path=$change.Path; Name=$change.Name; Existed=($null -ne $old); OldValue=$old }
    New-Item -Path $change.Path -Force | Out-Null
    New-ItemProperty -Path $change.Path -Name $change.Name -PropertyType DWord -Value $change.Value -Force | Out-Null
}
$backup | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $backupFile -Encoding utf8
Write-Host 'AdityaOS user preferences applied. Windows security and activation were not changed.' -ForegroundColor Green
Write-Host "Backup: $backupDir"
) {
        Write-Host 'No changes were made.'
        Write-Host 'Run with -Restore to restore a previous backup.'
        exit 0
    }
}
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
$changes = @(
    @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo'; Name='Enabled'; Value=0; Enabled=[bool]$config.disableAdvertisingId },
    @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SubscribedContent-338393Enabled'; Value=0; Enabled=[bool]$config.disableConsumerSuggestions }
)
$backup = @()
foreach ($change in $changes) {
    if (-not $change.Enabled) { continue }
    $old = $null
    if (Test-Path $change.Path) { $old = Get-ItemPropertyValue -Path $change.Path -Name $change.Name -ErrorAction SilentlyContinue }
    $backup += [pscustomobject]@{ Path=$change.Path; Name=$change.Name; Existed=($null -ne $old); OldValue=$old }
    New-Item -Path $change.Path -Force | Out-Null
    New-ItemProperty -Path $change.Path -Name $change.Name -PropertyType DWord -Value $change.Value -Force | Out-Null
}
$backup | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $backupFile -Encoding utf8
Write-Host 'AdityaOS user preferences applied. Windows security and activation were not changed.' -ForegroundColor Green
Write-Host "Backup: $backupDir"
