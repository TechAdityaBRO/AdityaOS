#define ProductName "AdityaOS Setup"
#define ProductVersion "1.0.40"
#ifndef RepoRoot
  #define RepoRoot AddBackslash(SourcePath) + ".."
#endif
#ifndef OutputDirectory
  #define OutputDirectory RepoRoot + "\\dist"
#endif
[Setup]
AppId={{8E2D06A1-44E8-4D42-A4B3-AD1A000001}
AppName={#ProductName}
AppVersion={#ProductVersion}
DefaultDirName={localappdata}\Programs\AdityaOS
DefaultGroupName=AdityaOS
PrivilegesRequired=lowest
ArchitecturesInstallIn64BitMode=x64
OutputDir={#OutputDirectory}
OutputBaseFilename=AdityaOS-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
Uninstallable=yes
[Files]
Source: "{#OutputDirectory}\payload\AdityaOSLauncher.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#RepoRoot}\installer\AdityaOS.Setup.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#RepoRoot}\config\privacy.json"; DestDir: "{app}\config"; Flags: ignoreversion
Source: "{#RepoRoot}\config\security.json"; DestDir: "{app}\config"; Flags: ignoreversion
Source: "{#RepoRoot}\config\gaming.json"; DestDir: "{app}\config"; Flags: ignoreversion
Source: "{#OutputDirectory}\payload\en-US\AdityaOSLauncher.exe.mui"; DestDir: "{app}\en-US"; Flags: ignoreversion
[Icons]
Name: "{group}\AdityaOS Setup"; Filename: "{app}\AdityaOSLauncher.exe"; WorkingDir: "{app}"
[Run]
Filename: "{app}\AdityaOSLauncher.exe"; Description: "Launch AdityaOS Setup"; Flags: postinstall nowait skipifsilent
