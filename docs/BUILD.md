# Building AdityaOS

AdityaOS now uses a shared setup engine packaged as both an EXE and an MSI. The earlier ISO build plan is not the active installer path.

See [INSTALLER.md](INSTALLER.md) for the supported build process:

```powershell
pwsh -File .\installer\Build-Installers.ps1
```

The build requires Windows, Inno Setup 6, and WiX Toolset v4. It creates `dist\AdityaOS-Setup.exe` and `dist\AdityaOS-Setup.msi`.

The packages install the same setup payload. They do not include Windows installation media, alter Windows activation, or disable security features. Clean Windows 11 x64 VM testing is required before a public release.
