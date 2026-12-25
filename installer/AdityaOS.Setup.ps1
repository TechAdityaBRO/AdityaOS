[CmdletBinding()]
param([switch]$Gui,[switch]$Apply,[switch]$Restore)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$installRoot = $PSScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $installRoot 'config') -PathType Container)) {
    $installRoot = Split-Path -Parent $PSScriptRoot
}
$configRoot = Join-Path $installRoot 'config'
$backupRoot = Join-Path $env:LOCALAPPDATA 'AdityaOS\Backup'
$backupFile = Join-Path $backupRoot 'registry-backup.json'

function Get-AdityaOSChanges {
    $privacy = Get-Content -LiteralPath (Join-Path $configRoot 'privacy.json') -Raw | ConvertFrom-Json
    $security = Get-Content -LiteralPath (Join-Path $configRoot 'security.json') -Raw | ConvertFrom-Json
    if ($security.preserveSecureBootCompatibility -ne $true -or $security.preserveTpmRequirements -ne $true -or
        $security.bypassActivation -eq $true -or $security.disableSecurityMitigations -eq $true -or
        $security.removeDefender -eq $true -or $security.removeFirewall -eq $true) {
        throw 'AdityaOS security configuration failed validation. No changes were made.'
    }
    return @(
        @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo';Name='Enabled';Value=0;Enabled=[bool]$privacy.disableAdvertisingId},
        @{Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager';Name='SubscribedContent-338393Enabled';Value=0;Enabled=[bool]$privacy.disableConsumerSuggestions}
    ) | Where-Object { $_.Enabled }
}

function Invoke-AdityaOSApply {
    $changes = @(Get-AdityaOSChanges)
    if ($changes.Count -eq 0) { return 'No preferences are enabled in the configuration.' }
    New-Item -ItemType Directory -Path $backupRoot -Force | Out-Null
    if (-not (Test-Path -LiteralPath $backupFile)) {
        $backup = foreach ($change in $changes) {
            $oldValue = $null; $hadValue = $false
            if (Test-Path -LiteralPath $change.Path) {
                $key = Get-Item -LiteralPath $change.Path
                if ($key.GetValueNames() -contains $change.Name) {
                    $oldValue = $key.GetValue($change.Name)
                    $hadValue = $true
                }
            }
            [pscustomobject]@{Path=$change.Path;Name=$change.Name;Existed=$hadValue;OldValue=$oldValue}
        }
        $backup | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $backupFile -Encoding UTF8
    }
    foreach ($change in $changes) {
        New-Item -Path $change.Path -Force | Out-Null
        New-ItemProperty -LiteralPath $change.Path -Name $change.Name -PropertyType DWord -Value ([int]$change.Value) -Force | Out-Null
    }
    return "Applied $($changes.Count) per-user preferences. Previous values are backed up."
}

function Invoke-AdityaOSRestore {
    if (-not (Test-Path -LiteralPath $backupFile)) { throw 'No saved AdityaOS backup was found.' }
    $entries = @(Get-Content -LiteralPath $backupFile -Raw | ConvertFrom-Json)
    foreach ($entry in $entries) {
        if ($entry.Existed) {
            New-Item -Path $entry.Path -Force | Out-Null
            New-ItemProperty -LiteralPath $entry.Path -Name $entry.Name -PropertyType DWord -Value ([int]$entry.OldValue) -Force | Out-Null
        } else {
            Remove-ItemProperty -LiteralPath $entry.Path -Name $entry.Name -ErrorAction SilentlyContinue
        }
    }
    Remove-Item -LiteralPath $backupFile -Force
    return 'Restored the saved Windows user preferences.'
}

function Show-AdityaOSGamingGui {
    Add-Type -AssemblyName System.Windows.Forms
    $form = New-Object System.Windows.Forms.Form
    $form.Text = 'AdityaOS Gaming Setup'
    $form.StartPosition = 'CenterParent'
    $form.Size = New-Object System.Drawing.Size(520,310)
    $form.BackColor = [Drawing.Color]::FromArgb(16,23,38)
    $form.ForeColor = [Drawing.Color]::FromArgb(238,244,255)
    $form.Font = New-Object Drawing.Font('Segoe UI',10)
    $heading = New-Object Windows.Forms.Label
    $heading.Text = 'Gaming setup'
    $heading.Font = New-Object Drawing.Font('Segoe UI Semibold',20)
    $heading.Location = New-Object Drawing.Point(26,20)
    $heading.Size = New-Object Drawing.Size(450,38)
    $form.Controls.Add($heading)
    $description = New-Object Windows.Forms.Label
    $description.Text = 'Use Windows-supported settings. AdityaOS does not disable security protections or remove system services.'
    $description.Location = New-Object Drawing.Point(28,68)
    $description.Size = New-Object Drawing.Size(455,48)
    $form.Controls.Add($description)
    $gameMode = New-Object Windows.Forms.Button
    $gameMode.Text = 'Game Mode'
    $gameMode.Location = New-Object Drawing.Point(28,130)
    $gameMode.Size = New-Object Drawing.Size(140,42)
    $gameMode.Add_Click({ Start-Process 'ms-settings:gaming-gamemode' })
    $form.Controls.Add($gameMode)
    $graphics = New-Object Windows.Forms.Button
    $graphics.Text = 'Graphics'
    $graphics.Location = New-Object Drawing.Point(183,130)
    $graphics.Size = New-Object Drawing.Size(140,42)
    $graphics.Add_Click({ Start-Process 'ms-settings:display-advancedgraphics' })
    $form.Controls.Add($graphics)
    $power = New-Object Windows.Forms.Button
    $power.Text = 'Power mode'
    $power.Location = New-Object Drawing.Point(338,130)
    $power.Size = New-Object Drawing.Size(140,42)
    $power.Add_Click({ Start-Process 'ms-settings:powersleep' })
    $form.Controls.Add($power)
    $tips = New-Object Windows.Forms.Label
    $tips.Text = "Recommended: keep Game Mode on; enable windowed-game optimizations when supported; set a game to High performance GPU only if your PC has multiple GPUs; use Best performance while plugged in if temperatures are normal. These are user choices, not automatic tweaks."
    $tips.Location = New-Object Drawing.Point(30,190)
    $tips.Size = New-Object Drawing.Size(455,75)
    $tips.ForeColor = [Drawing.Color]::FromArgb(170,195,220)
    $form.Controls.Add($tips)
    [void]$form.ShowDialog()
}
function Show-AdityaOSGui {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    [System.Windows.Forms.Application]::EnableVisualStyles()
    $form = New-Object System.Windows.Forms.Form
    $form.Text='AdityaOS Setup';$form.StartPosition='CenterScreen';$form.Size=New-Object System.Drawing.Size(560,440)
    $form.MinimumSize=New-Object System.Drawing.Size(560,440);$form.BackColor=[Drawing.Color]::FromArgb(16,23,38)
    $form.ForeColor=[Drawing.Color]::FromArgb(238,244,255);$form.Font=New-Object Drawing.Font('Segoe UI',10)
    $heading=New-Object Windows.Forms.Label;$heading.Text='AdityaOS Setup';$heading.Font=New-Object Drawing.Font('Segoe UI Semibold',22)
    $heading.Location=New-Object Drawing.Point(28,22);$heading.Size=New-Object Drawing.Size(460,42);$form.Controls.Add($heading)
    $description=New-Object Windows.Forms.Label;$description.Text='Configure Windows preferences and gaming settings with safe, built-in controls.'
    $description.Location=New-Object Drawing.Point(30,78);$description.Size=New-Object Drawing.Size(465,45);$form.Controls.Add($description)
    $security=New-Object Windows.Forms.Label;$security.Text='Defender, Firewall, SmartScreen, UAC, Windows Update, activation, Secure Boot and TPM are not modified.'
    $security.ForeColor=[Drawing.Color]::FromArgb(154,177,207);$security.Location=New-Object Drawing.Point(30,130)
    $security.Size=New-Object Drawing.Size(465,48);$form.Controls.Add($security)
    $gamingButton=New-Object Windows.Forms.Button;$gamingButton.Text='Open gaming setup';$gamingButton.Location=New-Object Drawing.Point(30,190)
    $gamingButton.Size=New-Object Drawing.Size(190,38);$gamingButton.FlatStyle='Flat'
    $gamingButton.BackColor=[Drawing.Color]::FromArgb(36,49,70);$gamingButton.ForeColor=[Drawing.Color]::White
    $gamingButton.Add_Click({ Show-AdityaOSGamingGui });$form.Controls.Add($gamingButton)
    $status=New-Object Windows.Forms.Label;$status.Text='Ready. Nothing has changed.';$status.Location=New-Object Drawing.Point(30,245)
    $status.Size=New-Object Drawing.Size(490,42);$form.Controls.Add($status)
    $applyButton=New-Object Windows.Forms.Button;$applyButton.Text='Apply preferences';$applyButton.Location=New-Object Drawing.Point(30,320)
    $applyButton.Size=New-Object Drawing.Size(175,38);$applyButton.FlatStyle='Flat'
    $applyButton.BackColor=[Drawing.Color]::FromArgb(125,190,255);$applyButton.ForeColor=[Drawing.Color]::FromArgb(10,20,35)
    $applyButton.Add_Click({
        $choice = [Windows.Forms.MessageBox]::Show('Apply the configured per-user preferences? Your current values will be backed up first.', 'Confirm AdityaOS changes', 'YesNo', 'Question')
        if ($choice -ne [Windows.Forms.DialogResult]::Yes) { return }
        try {
            $status.Text = Invoke-AdityaOSApply
            [Windows.Forms.MessageBox]::Show($status.Text, 'AdityaOS Setup', 'OK', 'Information') | Out-Null
        } catch {
            [Windows.Forms.MessageBox]::Show($_.Exception.Message, 'AdityaOS Setup', 'OK', 'Error') | Out-Null
        }
    })
    $form.Controls.Add($applyButton)
    $restoreButton=New-Object Windows.Forms.Button;$restoreButton.Text='Restore previous settings'
    $restoreButton.Location=New-Object Drawing.Point(215,320);$restoreButton.Size=New-Object Drawing.Size(205,38)
    $restoreButton.FlatStyle='Flat';$restoreButton.BackColor=[Drawing.Color]::FromArgb(36,49,70);$restoreButton.ForeColor=[Drawing.Color]::White
    $restoreButton.Add_Click({
        $choice = [Windows.Forms.MessageBox]::Show('Restore the saved Windows user preferences?', 'Confirm restore', 'YesNo', 'Question')
        if ($choice -ne [Windows.Forms.DialogResult]::Yes) { return }
        try {
            $status.Text = Invoke-AdityaOSRestore
            [Windows.Forms.MessageBox]::Show($status.Text, 'AdityaOS Setup', 'OK', 'Information') | Out-Null
        } catch {
            [Windows.Forms.MessageBox]::Show($_.Exception.Message, 'AdityaOS Setup', 'OK', 'Warning') | Out-Null
        }
    })
    $form.Controls.Add($restoreButton);[void]$form.ShowDialog()
}

if ($Gui) { Show-AdityaOSGui }
elseif ($Restore) { Invoke-AdityaOSRestore }
elseif ($Apply) { Invoke-AdityaOSApply }
else { Write-Host 'AdityaOS Setup preview only. No changes have been made. Use -Gui to open the setup window.' }
