#define ProductName "AdityaOS Setup"
#define ProductVersion "0.2.0"
#ifndef RepoRoot
  #define RepoRoot AddBackslash(SourcePath) + ".."
#endif
[Setup]
AppId={{8E2D06A1-44E8-4D42-A4B3-AD1A000001}
AppName={#ProductName}
AppVersion={#ProductVersion}
DefaultDirName={localappdata}\Programs\AdityaOS
DefaultGroupName=AdityaOS
PrivilegesRequired=lowest
ArchitecturesInstallIn64BitMode=x64
OutputDir={#RepoRoot}\dist
OutputBaseFilename=AdityaOS-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
Uninstallable=yes
[Files]
Source: "{#RepoRoot}\installer\AdityaOS.Setup.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#RepoRoot}\config\privacy.json"; DestDir: "{app}\config"; Flags: ignoreversion
Source: "{#RepoRoot}\config\security.json"; DestDir: "{app}\config"; Flags: ignoreversion
[Icons]
Name: "{group}\AdityaOS Setup"; Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File ""{app}\AdityaOS.Setup.ps1"" -Gui"; WorkingDir: "{app}"
[Run]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File ""{app}\AdityaOS.Setup.ps1"" -Gui"; Description: "Launch AdityaOS Setup"; Flags: postinstall nowait skipifsilent
