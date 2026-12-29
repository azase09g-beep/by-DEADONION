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
#ifndef ExpectedGameExeSHA256
  #ifdef TestInstallerWrongGameHash
    #define ExpectedGameExeSHA256 "0000000000000000000000000000000000000000000000000000000000000000"
  #else
    #define ExpectedGameExeSHA256 GetSHA256OfFile(BuildDir + "\DEADONION.exe")
  #endif
#endif
#ifndef ExpectedReadmeSHA256
  #define ExpectedReadmeSHA256 GetSHA256OfFile(BuildDir + "\README-Windows11.txt")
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
WizardImageFile=assets\deadonion_wizard.png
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
en.StatusPreparing=Preparing DEADONION setup...
en.StatusInstalling=Installing DEADONION game files...
en.StatusInstallingPercent=Installing game files... {0}%
en.StatusVerifyingGame=Verifying DEADONION game executable...
en.StatusVerifyingReadme=Verifying installation documentation...
en.StatusFinalizing=Finalizing shortcuts and installation settings...
en.IntegrityCheckFailed=Integrity verification failed for {0}. Expected SHA-256: {1}. Actual SHA-256: {2}. Setup cannot continue.
en.GameExecutable=game executable
en.InstallReadme=installation README
ru.ShortcutGroup=Дополнительные ярлыки:
ru.DesktopShortcutTask=Создать ярлык на рабочем столе
ru.LaunchGame=Запустить DEADONION сейчас
ru.DiskSpaceCheckError=На выбранном диске свободно менее 250 МБ. Выберите другой диск или освободите место перед продолжением.
ru.DiskSpaceQueryError=Не удалось проверить свободное место на выбранном диске. Выберите другой диск или другое место установки.
ru.StatusPreparing=Подготовка установки DEADONION...
ru.StatusInstalling=Установка файлов DEADONION...
ru.StatusInstallingPercent=Установка файлов игры... {0}%
ru.StatusVerifyingGame=Проверка исполняемого файла DEADONION...
ru.StatusVerifyingReadme=Проверка документации установки...
ru.StatusFinalizing=Создание ярлыков и завершение установки...
ru.IntegrityCheckFailed=Проверка целостности файла «{0}» не пройдена. Ожидался SHA-256: {1}. Получен SHA-256: {2}. Установка будет остановлена.
ru.GameExecutable=исполняемый файл игры
ru.InstallReadme=файл README установки

[Tasks]
Name: "desktopicon"; Description: "{cm:DesktopShortcutTask}"; GroupDescription: "{cm:ShortcutGroup}"

[Files]
Source: "{#BuildDir}\DEADONION.exe"; DestDir: "{app}"; Flags: ignoreversion; AfterInstall: VerifyInstalledGameExe
Source: "{#BuildDir}\README-Windows11.txt"; DestDir: "{app}"; Flags: ignoreversion; AfterInstall: VerifyInstalledReadme

[Icons]
Name: "{group}\DEADONION"; Filename: "{app}\DEADONION.exe"; WorkingDir: "{app}"
Name: "{autodesktop}\DEADONION"; Filename: "{app}\DEADONION.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\DEADONION.exe"; Description: "{cm:LaunchGame}"; Flags: postinstall nowait skipifsilent

[Code]
const
  RequiredFreeSpaceMB = {#MinimumFreeSpaceMB};
  ExpectedGameExeSHA256 = '{#ExpectedGameExeSHA256}';
  ExpectedReadmeSHA256 = '{#ExpectedReadmeSHA256}';

procedure VerifyInstalledGameExe;
var
  ActualHash: String;
begin
  if not WizardSilent then
  begin
    WizardForm.StatusLabel.Caption := CustomMessage('StatusVerifyingGame');
    WizardForm.Update;
  end;

  ActualHash := GetSHA256OfFile(ExpandConstant('{app}\DEADONION.exe'));
  if CompareText(ActualHash, ExpectedGameExeSHA256) <> 0 then
  begin
    Log('DEADONION: integrity check FAILED game EXE expected=' +
      ExpectedGameExeSHA256 + ' actual=' + ActualHash);
    RaiseException(FmtMessage(CustomMessage('IntegrityCheckFailed'),
      [CustomMessage('GameExecutable'), ExpectedGameExeSHA256, ActualHash]));
  end;
  Log('DEADONION: integrity check PASS game EXE SHA256=' + ActualHash);
end;

procedure VerifyInstalledReadme;
var
  ActualHash: String;
begin
  if not WizardSilent then
  begin
    WizardForm.StatusLabel.Caption := CustomMessage('StatusVerifyingReadme');
    WizardForm.Update;
  end;

  ActualHash := GetSHA256OfFile(ExpandConstant('{app}\README-Windows11.txt'));
  if CompareText(ActualHash, ExpectedReadmeSHA256) <> 0 then
  begin
    Log('DEADONION: integrity check FAILED README expected=' +
      ExpectedReadmeSHA256 + ' actual=' + ActualHash);
    RaiseException(FmtMessage(CustomMessage('IntegrityCheckFailed'),
      [CustomMessage('InstallReadme'), ExpectedReadmeSHA256, ActualHash]));
  end;
  Log('DEADONION: integrity check PASS README SHA256=' + ActualHash);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then
  begin
    Log('DEADONION: installation progress started');
    if not WizardSilent then
    begin
      WizardForm.StatusLabel.Caption := CustomMessage('StatusInstalling');
      WizardForm.Update;
    end;
  end
  else if CurStep = ssPostInstall then
  begin
    Log('DEADONION: file copy and integrity checks completed');
    if not WizardSilent then
    begin
      WizardForm.StatusLabel.Caption := CustomMessage('StatusFinalizing');
      WizardForm.Update;
    end;
  end;
end;

procedure CurInstallProgressChanged(CurProgress, MaxProgress: Integer);
var
  Percent: Integer;
begin
  if (not WizardSilent) and (MaxProgress > 0) then
  begin
    Percent := (CurProgress * 100) div MaxProgress;
    if Percent > 100 then
      Percent := 100;
    WizardForm.StatusLabel.Caption :=
      FmtMessage(CustomMessage('StatusInstallingPercent'), [IntToStr(Percent)]);
  end;
end;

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
