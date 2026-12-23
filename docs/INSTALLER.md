# AdityaOS Installer

AdityaOS now uses one setup engine and two Windows package formats:

- `AdityaOS-Setup.exe` — Inno Setup package.
- `AdityaOS-Setup.msi` — WiX Toolset package.

Both packages carry the same PowerShell setup engine and the same privacy/security configuration. They install the same files under the current user's LocalAppData. Neither package is a Windows operating-system image or a replacement for Windows Setup.

## What setup changes

The shared engine currently supports two reversible, per-user preferences from `config/privacy.json`: the advertising ID preference and one consumer-suggestion preference. It stores previous values under `%LOCALAPPDATA%\AdityaOS\Backup\registry-backup.json`.

Preview without changes:

```powershell
powershell.exe -NoProfile -File .\AdityaOS.Setup.ps1
```

Apply the configured preferences:

```powershell
powershell.exe -NoProfile -File .\AdityaOS.Setup.ps1 -Apply
```

Restore the values saved by the last apply:

```powershell
powershell.exe -NoProfile -File .\AdityaOS.Setup.ps1 -Restore
```

The setup does not activate Windows, bypass licensing, remove security components, turn off Defender/Firewall/SmartScreen/UAC, disable Windows Update, or alter Secure Boot/TPM requirements. Windows activation remains Microsoft's normal licensing process.

## Build both packages

On Windows, install Inno Setup 6 and WiX Toolset v4, then run:

```powershell
pwsh -File .\installer\Build-Installers.ps1
```

Outputs are written to `dist\AdityaOS-Setup.exe` and `dist\AdityaOS-Setup.msi`.

The EXE and MSI are package formats for the same setup payload. They are not two separate implementations. A release build must be tested on clean Windows 11 x64 virtual machines before public distribution.

## Requested source formats

- `.ps1` is the shared setup engine and build automation.
- `.cmd` and `.Shell` are convenience entry points.
- `.py` validates configuration.
- `.cpp`, `.rs`, `.zig`, and `.c3` are optional launcher experiments; they are not included in the production package and do not duplicate the setup logic.
- `.rc` is the Windows version-resource source. A real `.exe.mui` is a compiled Windows resource artifact, not a text source file; it is not checked in as a fake or unbuilt binary.

The initial release package does not yet contain a compiled native launcher or satellite MUI binary. Those should only be added after the Windows toolchain build and localization tests pass.
