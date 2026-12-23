# Publishing an AdityaOS ISO

## Current limitation

The current image-build script is still preflight-only. It checks the build machine and genuine Windows ISO, and writes a manifest; it does not yet customize Windows or produce a finished AdityaOS ISO. Do not publish the preflight manifest as an operating-system image.

## Publish a completed ISO

After a tested ISO has been created on the trusted Windows build runner:

1. Keep the ISO on the runner in a known local path.
2. Open the repository Actions tab and select Publish AdityaOS ISO release.
3. Run the workflow with the absolute ISO path, a new tag such as v0.1.0-preview.1, and a release title.
4. The workflow checks that the file exists and has an .iso extension, rejects unexpectedly small files, calculates SHA-256, creates the GitHub Release, and uploads the ISO plus checksum.
5. Verify the release and checksum before sharing the download.

The website reads the public GitHub Releases API and displays published releases and ISO assets automatically. A newly published release should appear on the website after the browser refreshes the page.

## Runner safety

The workflow requires the dedicated self-hosted Windows runner labelled adityaos-build. Keep it private to trusted maintainers. Never allow pull-request code from untrusted contributors to execute on this runner. The workflow needs repository contents write permission to create releases.

## Next engineering milestone

Connect the tested DISM/Oscdimg image-build pipeline to this publishing step so a successful image build can trigger publication without manually entering an ISO path. Until the image builder exists and passes VM testing, release publication is intentionally a separate step.
