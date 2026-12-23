# Publishing AdityaOS installers

## Build artifacts

The Windows installer workflow builds both `AdityaOS-Setup.exe` and `AdityaOS-Setup.msi` from the same payload and uploads them to the GitHub Actions run as `AdityaOS-installers`.

1. Open the Actions tab and select **Build AdityaOS installers**.
2. Run the workflow on the main branch.
3. Confirm configuration validation, native C++ compilation, Inno Setup packaging, and WiX packaging all pass.
4. Download the artifact and test both package formats on clean Windows 11 x64 virtual machines.
5. Test installation, launching the setup window, applying preferences, restoring preferences, upgrading, and uninstalling.
6. After clean-VM tests pass, create and push a version tag such as `v0.2.0`. The `Publish AdityaOS installer release` workflow rebuilds the tagged source, validates it, generates SHA-256 files, and attaches the EXE, MSI, and checksums to a GitHub Release.

Do not publish a package that has not passed the clean-machine test matrix. Do not upload Windows installation media or activation-bypass tools.

## Website

The AdityaOS website reads public GitHub Releases and displays attached `.exe` and `.msi` files with checksum assets. The site does not claim that a package exists until a release actually contains it.

## Signing

Before a public stable release, sign the EXE and MSI with a legitimate code-signing certificate and verify the signatures. Never embed signing keys or certificates with private keys in the repository or workflow source.
