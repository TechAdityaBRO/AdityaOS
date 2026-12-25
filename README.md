# AdityaOS

**A developer-focused Windows 11 setup and customization project.**

AdityaOS v1.0.40 provides one Windows setup engine in two familiar package formats: `AdityaOS-Setup.exe` and `AdityaOS-Setup.msi`. Both install the same app, native launcher, configuration, and reversible per-user preference controls.

AdityaOS is not a separate Windows kernel or a modified Windows image. It runs on a genuine, properly licensed Windows installation. Windows activation remains Microsoft's normal licensing process.

## What the installer does

- Opens a native Windows launcher and a simple AdityaOS setup window.
- Offers explicit Apply and Restore actions for a small set of reversible per-user preferences.
- Saves previous values before changing them.
- Includes the reviewed gaming profile in both installer packages.
- Keeps Microsoft Defender, Firewall, SmartScreen, UAC, Windows Update, Windows Recovery, Secure Boot compatibility, and TPM requirements intact.
- Does not include activation bypasses or third-party activation scripts.

## Gaming setup

AdityaOS includes a guided entry point to Windows Game Mode, per-game graphics preferences, windowed-game optimizations, and power mode. It opens the official Windows Settings pages instead of applying opaque tweaks. Security mitigations, driver services, Windows Update, and system components are left alone. See [docs/GAMING.md](docs/GAMING.md) for the safety rules and recommendations.

## Installer packages

- `AdityaOS-Setup.exe` — Inno Setup installer.
- `AdityaOS-Setup.msi` — Windows Installer package built with WiX.

Both install the same payload. See [docs/INSTALLER.md](docs/INSTALLER.md) for build, install, and restore details.

## Build

On Windows, install Inno Setup 6, WiX Toolset v4, and Visual Studio C++ Build Tools with the Windows SDK. Then run:

```powershell
pwsh -File .\installer\Build-Installers.ps1
```

CI builds both packages on a GitHub-hosted Windows runner and uploads them as workflow artifacts. A successful build is not the same as a tested public release; clean Windows 11 VM install, launch, upgrade, restore, and uninstall tests remain required.

## Repository layout

```text
config/                 Reviewed JSON configuration
docs/                   Installer, security, and release documentation
installer/              Shared setup engine and EXE/MSI packaging
native/                 Compiled Win32 launcher and version resources
packages/               Optional developer package manifest
scripts/                PowerShell configuration validation
tests/                  Configuration tests
tools/                  Python configuration validator
.github/workflows/      Windows validation and installer builds
```

## Validation

```powershell
pwsh -File .\scripts\Test-Configuration.ps1
python .\tools\validate-config.py
```

## License

Project source is licensed under GNU GPL-3.0 as declared by the repository LICENSE file. Microsoft Windows and third-party build tools remain subject to their respective licenses.
