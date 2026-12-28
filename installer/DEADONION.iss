#define AppName "DEADONION"
#define AppVersion "0.1.0"
#define AppPublisher "DEADONION"
#ifndef BuildDir
  #define BuildDir "build\windows"
#endif
#ifndef MinimumFreeSpaceMB
  #define MinimumFreeSpaceMB 250
#endif
#ifndef InstallerOutputDir
  #define InstallerOutputDir "..\build\installer"
#endif

[Setup]
AppId={{A9D4F5C2-8B1E-4C6F-9D30-DAED0A110001}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={localappdata}\Programs\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesInstallIn64BitMode=x64
ArchitecturesAllowed=x64
OutputDir={#InstallerOutputDir}
OutputBaseFilename=DEADONION-Windows11-Setup-x64
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ShowLanguageDialog=yes
UninstallDisplayIcon={app}\DEADONION.exe
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"

[Messages]
en.FinishedHeadingLabel=DEADONION is ready to play
en.FinishedLabelNoIcons=DEADONION was installed successfully.%n%nUse the Desktop or Start Menu shortcut to launch the game. Your settings and save slots are kept in your Windows user profile.
en.FinishedLabel=DEADONION was installed successfully.%n%nUse the Desktop or Start Menu shortcut to launch the game. Your settings and save slots are kept in your Windows user profile.
en.ClickFinish=Click Finish to close Setup.
ru.FinishedHeadingLabel=DEADONION готова к запуску
ru.FinishedLabelNoIcons=DEADONION успешно установлена.%n%nЗапустите игру с ярлыка на рабочем столе или в меню «Пуск». Настройки и сохранения хранятся в профиле Windows и сохраняются при удалении игры.
ru.FinishedLabel=DEADONION успешно установлена.%n%nЗапустите игру с ярлыка на рабочем столе или в меню «Пуск». Настройки и сохранения хранятся в профиле Windows и сохраняются при удалении игры.
ru.ClickFinish=Нажмите «Готово», чтобы закрыть программу установки.

[CustomMessages]
en.ShortcutGroup=Additional shortcuts:
en.DesktopShortcutTask=Create a desktop shortcut
en.LaunchGame=Launch DEADONION now
en.DiskSpaceCheckError=The selected drive has less than 250 MB of free space. Choose another drive or free up space before continuing.
en.DiskSpaceQueryError=Setup could not verify the available disk space on the selected drive. Choose another drive or try a different location.
ru.ShortcutGroup=Дополнительные ярлыки:
ru.DesktopShortcutTask=Создать ярлык на рабочем столе
ru.LaunchGame=Запустить DEADONION сейчас
ru.DiskSpaceCheckError=На выбранном диске свободно менее 250 МБ. Выберите другой диск или освободите место перед продолжением.
ru.DiskSpaceQueryError=Не удалось проверить свободное место на выбранном диске. Выберите другой диск или другое место установки.

[Tasks]
Name: "desktopicon"; Description: "{cm:DesktopShortcutTask}"; GroupDescription: "{cm:ShortcutGroup}"

[Files]
Source: "{#BuildDir}\DEADONION.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#BuildDir}\README-Windows11.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\DEADONION"; Filename: "{app}\DEADONION.exe"; WorkingDir: "{app}"
Name: "{autodesktop}\DEADONION"; Filename: "{app}\DEADONION.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\DEADONION.exe"; Description: "{cm:LaunchGame}"; Flags: postinstall nowait skipifsilent

[Code]
const
  RequiredFreeSpaceMB = {#MinimumFreeSpaceMB};

function NextButtonClick(CurPageID: Integer): Boolean;
var
  TargetDrive: String;
  FreeBytes, TotalBytes, RequiredBytes: Int64;
begin
  Result := True;

  if CurPageID = wpSelectDir then
  begin
    TargetDrive := ExtractFileDrive(WizardDirValue);
    if TargetDrive = '' then
      TargetDrive := WizardDirValue
    else if (Length(TargetDrive) = 2) and (TargetDrive[2] = ':') then
      TargetDrive := TargetDrive + '\';

    if not GetSpaceOnDisk64(TargetDrive, FreeBytes, TotalBytes) then
    begin
      Log('DEADONION: disk space check could not inspect target ' + TargetDrive);
      if not WizardSilent then
        MsgBox(CustomMessage('DiskSpaceQueryError'), mbError, MB_OK);
      Result := False;
      Exit;
    end;

    RequiredBytes := Int64(RequiredFreeSpaceMB) * 1024 * 1024;
    if FreeBytes < RequiredBytes then
    begin
      Log('DEADONION: disk space check rejected target ' + TargetDrive +
        '; free MB=' + IntToStr(FreeBytes div (1024 * 1024)) +
        '; required MB=' + IntToStr(RequiredFreeSpaceMB));
      if not WizardSilent then
        MsgBox(CustomMessage('DiskSpaceCheckError'), mbError, MB_OK);
      Result := False;
    end;
  end;
end;

// Deliberately no [UninstallDelete] section:
// Godot user:// settings and save slots live in the user's AppData profile.
// Uninstall removes only installed program files and shortcuts, preserving saves.
