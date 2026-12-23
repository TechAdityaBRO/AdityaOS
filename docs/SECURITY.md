# AdityaOS security policy

AdityaOS follows a security-preserving customization model.

## Required protections
- Microsoft Defender Antivirus remains installed and enabled.
- Windows Firewall remains enabled.
- UAC and SmartScreen remain enabled.
- Windows Update and servicing components remain available.
- Secure Boot and TPM compatibility are preserved.
- Windows Recovery Environment is retained.
- No activation, account-security, or licensing bypasses are included.

## Build supply chain
- Obtain Windows media directly from Microsoft.
- Verify downloaded files and executable signatures.
- Pin GitHub Actions to reviewed immutable commit SHAs before production use.
- Do not run untrusted pull-request code on self-hosted runners.
- Keep signing keys, tokens, and runner credentials out of the repository.
- Publish SHA-256 checksums and a build manifest with every release.

Report suspected vulnerabilities privately to the repository maintainer.
