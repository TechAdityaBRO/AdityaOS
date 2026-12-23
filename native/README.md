# Native Windows launcher

`AdityaOSLauncher.cpp` is the production Win32 GUI-subsystem launcher. It resolves its own installation directory and starts the shared PowerShell WinForms setup window. It is compiled with MSVC and linked with the Windows resource file in CI. Both installer formats ship the same compiled launcher and setup engine.

The resource source is embedded in the launcher executable. A separate `.exe.mui` satellite is not generated because the current release has one built-in English resource set and no satellite localization payload.
