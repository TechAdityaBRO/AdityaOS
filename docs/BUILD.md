# Building AdityaOS

AdityaOS builds a Windows EXE installer and MSI package from one shared setup payload.

## Prerequisites

Install on a Windows x64 machine:

- Visual Studio C++ Build Tools with the Windows SDK (`cl.exe`, `rc.exe`, and `link.exe`)
- Inno Setup 6
- WiX Toolset v4
- PowerShell 7 (for the build script)

## Build

```powershell
pwsh -File .\scripts\Test-Configuration.ps1
python .\tools\validate-config.py
pwsh -File .\installer\Build-Installers.ps1
```

The build compiles the native Win32 launcher, embeds its version resources, creates `en-US\\AdityaOSLauncher.exe.mui`, stages the shared setup engine and configuration, then produces:

- `dist\AdityaOS-Setup.exe`
- `dist\AdityaOS-Setup.msi`

The Windows GitHub Actions workflow runs the same build and uploads both files as artifacts. See [INSTALLER.md](INSTALLER.md) for behavior and safety details.

No Windows installation image is built or included. Users need a genuine, properly licensed Windows installation.
