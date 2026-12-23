#define ProductName "AdityaOS Setup"
#define ProductVersion "0.1.0"
[Setup]
AppId={{8E2D06A1-44E8-4D42-A4B3-ADITYA000001}
AppName={#ProductName}
AppVersion={#ProductVersion}
DefaultDirName={localappdata}\Programs\AdityaOS
PrivilegesRequired=lowest
ArchitecturesInstallIn64BitMode=x64
OutputDir=..\dist
OutputBaseFilename=AdityaOS-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
Uninstallable=yes
[Files]
Source: "AdityaOS.Setup.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\config\privacy.json"; DestDir: "{app}\config"; Flags: ignoreversion
Source: "..\config\security.json"; DestDir: "{app}\config"; Flags: ignoreversion
[Icons]
Name: "{group}\AdityaOS Setup"; Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\AdityaOS.Setup.ps1"""
[Run]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\AdityaOS.Setup.ps1"""; Description: "Open AdityaOS Setup"; Flags: postinstall nowait skipifsilent
