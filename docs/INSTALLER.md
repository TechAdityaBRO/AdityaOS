# AdityaOS Installer

AdityaOS v1.0.40 produces one setup experience in two package formats:

- `AdityaOS-Setup.exe` — Inno Setup package.
- `AdityaOS-Setup.msi` — WiX Toolset v4 package.

Both install the same compiled Win32 launcher, PowerShell WinForms setup window, and JSON configuration, including the reviewed gaming profile. The launcher opens the shared setup window; the EXE and MSI do not contain separate configuration implementations.

## User experience

The installed app opens a Windows setup window with two actions:

- **Apply preferences** — saves the original values once, then applies the preferences enabled in `config/privacy.json`.
- **Restore previous settings** — restores the saved values and removes the backup.

The current preference set is intentionally small: Windows advertising ID and one consumer-suggestion preference. It changes only the current user's registry settings. It does not remove apps, services, drivers, or Windows components.

Backup location:

`%LOCALAPPDATA%\AdityaOS\Backup\registry-backup.json`

## Build requirements

- Windows 11 or Windows Server runner
- Visual Studio C++ Build Tools and Windows SDK (`cl.exe`, `rc.exe`, `link.exe`)
- Inno Setup 6 (`ISCC.exe`)
- WiX Toolset v4 (`wix.exe`)

Build both packages:

```powershell
pwsh -File .\installer\Build-Installers.ps1
```

The build compiles `native/AdityaOSLauncher.cpp`, embeds version 1.0.40 resources, and links the same resource set as `en-US\AdityaOSLauncher.exe.mui`. It stages the same payload for both package formats, including privacy, security, and gaming JSON configuration, then creates:

- `dist\AdityaOS-Setup.exe`
- `dist\AdityaOS-Setup.msi`

GitHub Actions builds these artifacts on Windows and uploads them to the workflow run. A successful build is not the same as a tested public release; install, launch, apply, restore, upgrade, and uninstall must be checked on clean Windows 11 x64 virtual machines.

## Safety and licensing

AdityaOS never activates Windows, bypasses licensing, or integrates third-party activation scripts. It does not turn off Defender, Firewall, SmartScreen, UAC, Windows Update, or Windows Recovery. It does not change Secure Boot or TPM requirements.

## Resources and source formats

- `.ps1`: shared setup engine and build automation.
- `.cpp`: compiled native Win32 launcher used by both packages.
- `.rc`: Windows version information compiled into the launcher and English MUI satellite.
- `.mui`: compiled English satellite resource installed under `en-US`.
- `.cmd`: Windows command-line entry point.
- `.Shell`: POSIX helper for configuration validation.
- `.py`: configuration validator.

The current UI is English-only. The MUI satellite contains version resources; it is not a translated interface.
