# AdityaOS

**A developer-focused Windows 11 Pro customization project.**

AdityaOS is a reproducible Windows 11 Pro customization project with a single setup engine packaged as both an EXE and MSI installer, plus a modern Fluent-inspired identity.

> AdityaOS is not a separate Windows kernel or a replacement for Microsoft Windows. It customizes a genuine, properly licensed Windows installation. Users must provide their own Windows license and activation.

## Project goals

- Keep Windows security and servicing features enabled.
- Provide a modern, consistent AdityaOS visual identity.
- Offer developer tools as optional post-install packages.
- Apply conservative, reversible gaming and workstation settings.
- Produce verifiable build manifests and SHA-256 checksums.
- Keep builds reproducible and reviewable.

## Safety principles

AdityaOS intentionally preserves Microsoft Defender, Windows Firewall, UAC, SmartScreen, Secure Boot compatibility, TPM requirements, Windows Update, and Windows Recovery Environment. It does not disable security mitigations, bypass activation, remove licensing checks, or patch protected boot components.

## Installer model

AdityaOS ships one setup engine in two package formats:

- `AdityaOS-Setup.exe` — Inno Setup package.
- `AdityaOS-Setup.msi` — WiX Toolset package.

Both install the same PowerShell setup engine and configuration. The current engine applies only reversible per-user preferences and provides a restore option. It does not create or install a Windows ISO. See [docs/INSTALLER.md](docs/INSTALLER.md).

## Repository layout

```text
config/                 Reviewed JSON configuration
docs/                   Build, security, installer, and release documentation
installer/              Shared setup engine and EXE/MSI packaging definitions
native/                 Optional native launcher experiments and resources
packages/               Optional developer package manifests
scripts/                PowerShell validation scripts
tests/                  Pester tests
tools/                  Portable configuration validation
.github/workflows/      CI validation and installer packaging
```

## Quick start

- Build both packages: [docs/INSTALLER.md](docs/INSTALLER.md)
- Configuration validation: `pwsh -File ./scripts/Test-Configuration.ps1`
- Python validation: `python ./tools/validate-config.py`

## Configuration

- [config/adityaos.json](config/adityaos.json) — project identity and build defaults
- [config/security.json](config/security.json) — security features that must remain enabled
- [config/privacy.json](config/privacy.json) — privacy defaults
- [config/gaming.json](config/gaming.json) — conservative gaming settings
- [packages/developer.json](packages/developer.json) — optional developer tools

## Status

The EXE/MSI installer foundation and Windows CI packaging workflow are in place. The first release still requires successful CI builds and clean-VM installation, apply, and restore tests. No production installer release is claimed yet.

## License

Project scripts and documentation: MIT. Microsoft Windows, Windows ADK, and third-party applications remain subject to their respective licenses.
