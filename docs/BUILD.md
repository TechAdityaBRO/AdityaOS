# Building AdityaOS

## Current status
The initial milestone validates configuration and build-machine prerequisites only. It does not yet modify Windows images or produce a finished ISO.

## Requirements
- Genuine, properly licensed Windows 11 Pro x64 ISO supplied by the builder.
- Updated Windows x64 build machine.
- Windows ADK Deployment Tools, including Oscdimg.
- PowerShell 7 recommended.
- Dedicated build directory with at least 100 GB free space for future full-image servicing.
- Administrator access only where required by official deployment tools.

Official references:
- [Download Windows 11](https://www.microsoft.com/software-download/windows11)
- [Windows ADK installation](https://learn.microsoft.com/windows-hardware/get-started/adk-install)
- [DISM technical reference](https://learn.microsoft.com/windows-hardware/manufacture/desktop/dism---deployment-image-servicing-and-management-technical-reference-for-windows)
- [Mount and modify a Windows image](https://learn.microsoft.com/windows-hardware/manufacture/desktop/mount-and-modify-a-windows-image-using-dism)

## Validate configuration
```powershell
pwsh -File ./scripts/Test-Configuration.ps1
```

## Run preflight
```powershell
pwsh -File ./scripts/Build-AdityaOS.ps1 -WindowsIsoPath 'D:\ISO\Win11_English_x64.iso' -OutputDirectory 'D:\AdityaOS\output'
```

The current script verifies the input, configuration, DISM availability, and ADK Oscdimg presence. It writes a manifest and checksum but deliberately does not service or rebuild the image.

## Future image pipeline
The next milestone will add a tested, reversible DISM workflow: inspect edition indexes, stage a working copy, mount the selected Pro image, apply an explicit allow-list of changes, validate the mounted image, commit changes, and assemble UEFI-compatible media. Each stage must have cleanup and failure handling.

Never use unofficial Windows ISO downloads, activation bypasses, or scripts that remove security features.
