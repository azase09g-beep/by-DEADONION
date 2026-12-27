#define AppName "DEADONION"
#define AppVersion "0.1.0"
#define AppPublisher "DEADONION"
#ifndef BuildDir
  #define BuildDir "build\\windows"
#endif

[Setup]
AppId={{A9D4F5C2-8B1E-4C6F-9D30-DAED0A110001}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={localappdata}\\Programs\\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesInstallIn64BitMode=x64
ArchitecturesAllowed=x64
OutputDir=..\\build\\installer
OutputBaseFilename=DEADONION-Windows11-Setup-x64
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\\DEADONION.exe
CloseApplications=yes
RestartApplications=no

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[Files]
Source: "{#BuildDir}\\DEADONION.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildDir}\\README-Windows11.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\\DEADONION"; Filename: "{app}\\DEADONION.exe"; WorkingDir: "{app}"
Name: "{autodesktop}\\DEADONION"; Filename: "{app}\\DEADONION.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\\DEADONION.exe"; Description: "Launch DEADONION"; Flags: postinstall nowait skipifsilent

; Deliberately no [UninstallDelete] section:
; Godot user:// settings and save slots live in the user's AppData profile.
; Uninstall removes only installed program files and shortcuts, preserving saves.
