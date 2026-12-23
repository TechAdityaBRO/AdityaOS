# Optional native launcher experiments

The C++, Rust, Zig, and C3 files in this directory are exploratory launcher implementations. They are intentionally excluded from the production EXE/MSI packages. The PowerShell setup engine in `installer/AdityaOS.Setup.ps1` remains the single source of system-configuration behavior.

Do not ship one of these launchers until it has been compiled with a pinned toolchain, tested on clean Windows 11 x64, and verified to invoke only the shared setup engine.
