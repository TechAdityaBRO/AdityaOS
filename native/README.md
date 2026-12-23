# Native Windows launcher and resources

`AdityaOSLauncher.cpp` is the production Win32 GUI-subsystem launcher. It resolves its own installation directory and starts the shared PowerShell WinForms setup window. It is compiled with MSVC and linked with `AdityaOSLauncher.rc`.

The Windows resource compiler produces a resource file that is embedded in the launcher and also linked as the English satellite resource `en-US/AdityaOSLauncher.exe.mui`. Both the EXE and MSI packages install the launcher and its MUI resource. The satellite contains the current English version information; it is not a translated UI.
