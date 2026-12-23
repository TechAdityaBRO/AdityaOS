# AdityaOS

**A developer-focused Windows 11 Pro customization project.**

AdityaOS is a reproducible set of configuration, validation, and image-building scripts for creating a personalized Windows 11 Pro installation image with a modern Fluent-inspired identity.

> AdityaOS is not a separate Windows kernel or a replacement for Microsoft Windows. It customizes genuine Microsoft installation media. Users must provide their own properly licensed Windows installation media and activation.

## Project goals

- Keep Windows security and servicing features enabled.
- Provide a modern, consistent AdityaOS visual identity.
- Offer developer tools as optional post-install packages.
- Apply conservative, reversible gaming and workstation settings.
- Produce verifiable build manifests and SHA-256 checksums.
- Keep builds reproducible and reviewable.

## Safety principles

AdityaOS intentionally preserves Microsoft Defender, Windows Firewall, UAC, SmartScreen, Secure Boot compatibility, TPM requirements, Windows Update, and Windows Recovery Environment. It does not disable security mitigations, bypass activation, remove licensing checks, or patch protected boot components.

Custom boot animation replacement is not part of the initial release. Branding will use supported setup and desktop customization points without weakening Secure Boot or system integrity.

## Repository layout

```text
config/                 Reviewed JSON configuration
docs/                   Build, security, and release documentation
packages/               Optional developer package manifests
scripts/                PowerShell build and validation scripts
tests/                  Pester tests
branding/               AdityaOS-owned visual assets
.github/workflows/      CI validation and manual build workflow
```

## Build model

1. A maintainer supplies genuine Windows 11 Pro x64 media to a dedicated Windows build machine.
2. The machine has a compatible Windows ADK and Deployment Tools installed.
3. Validation runs before any image is mounted or modified.
4. DISM applies only documented, allow-listed settings and optional components.
5. The ISO is assembled locally with the Windows ADK `oscdimg` utility.
6. The build produces a manifest and SHA-256 checksum for verification.

GitHub-hosted runners are used for lightweight validation only. Full ISO builds require a dedicated, trusted Windows self-hosted runner with adequate free disk space. Never expose an untrusted pull request to a self-hosted runner.

## Quick start

See [docs/BUILD.md](docs/BUILD.md) for prerequisites and the manual build process.

## Configuration

- [config/adityaos.json](config/adityaos.json) — project identity and build defaults
- [config/security.json](config/security.json) — security features that must remain enabled
- [config/privacy.json](config/privacy.json) — privacy defaults
- [config/gaming.json](config/gaming.json) — conservative gaming settings
- [packages/developer.json](packages/developer.json) — optional developer tools

## Status

The repository scaffold is the first milestone. No ISO is produced by CI yet. The build scripts are intentionally staged and will be enabled only after they have been tested on a dedicated Windows build machine.

## License

Project scripts and documentation: MIT. Microsoft Windows, Windows ADK, and third-party applications remain subject to their respective licenses.
