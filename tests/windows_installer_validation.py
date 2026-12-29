#!/usr/bin/env python3
"""Static safety and UX checks for the Windows installer definition."""
from pathlib import Path
import struct
import sys

path = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("installer/DEADONION.iss")
text = path.read_text(encoding="utf-8")

required = [
    "PrivilegesRequired=lowest",
    "ArchitecturesAllowed=x64",
    "DEADONION.exe",
    "{autodesktop}",
    "{group}",
    "UninstallDisplayIcon=",
    "OutputDir={#InstallerOutputDir}",
    'WizardImageFile=assets\\deadonion_wizard.png',
    'Name: "en"; MessagesFile: "compiler:Default.isl"',
    'Name: "ru"; MessagesFile: "compiler:Languages\\Russian.isl"',
    "ShowLanguageDialog=yes",
    "#define MinimumFreeSpaceMB 250",
    "function NextButtonClick(CurPageID: Integer): Boolean;",
    "if CurPageID = wpSelectDir then",
    "GetSpaceOnDisk64(TargetDrive, FreeBytes, TotalBytes)",
    "Int64(RequiredFreeSpaceMB) * 1024 * 1024",
    "DEADONION: disk space check rejected target",
    "DEADONION: disk space check could not inspect target",
    "GetSHA256OfFile(BuildDir",
    "AfterInstall: VerifyInstalledGameExe",
    "AfterInstall: VerifyInstalledReadme",
    "ExpectedGameExeSHA256 = '{#ExpectedGameExeSHA256}'",
    "ExpectedReadmeSHA256 = '{#ExpectedReadmeSHA256}'",
    "DEADONION: integrity check PASS game EXE SHA256=",
    "DEADONION: integrity check PASS README SHA256=",
    "DEADONION: integrity check FAILED game EXE expected=",
    "procedure CurInstallProgressChanged(CurProgress, MaxProgress: Integer);",
    "StatusInstallingPercent",
    "no [UninstallDelete] section",
]
missing = [item for item in required if item not in text]
if missing:
    raise SystemExit("WINDOWS INSTALLER VALIDATION FAILED: missing " + ", ".join(missing))

if any(line.strip() == "[UninstallDelete]" for line in text.splitlines()):
    raise SystemExit("WINDOWS INSTALLER VALIDATION FAILED: uninstall must preserve AppData saves/settings")

desktop_task = next((line.strip() for line in text.splitlines()
                     if line.strip().startswith('Name: "desktopicon"')), "")
if not desktop_task or "Flags: unchecked" in desktop_task:
    raise SystemExit("WINDOWS INSTALLER VALIDATION FAILED: desktop shortcut must be enabled by default")

for language in ("en", "ru"):
    for message in (
        "FinishedHeadingLabel",
        "FinishedLabel",
        "FinishedLabelNoIcons",
        "ClickFinish",
    ):
        if f"{language}.{message}=" not in text:
            raise SystemExit(
                f"WINDOWS INSTALLER VALIDATION FAILED: missing {language}.{message} finish-page text"
            )
    for message in (
        "ShortcutGroup",
        "DesktopShortcutTask",
        "LaunchGame",
        "DiskSpaceCheckError",
        "DiskSpaceQueryError",
        "StatusPreparing",
        "StatusInstalling",
        "StatusInstallingPercent",
        "StatusVerifyingGame",
        "StatusVerifyingReadme",
        "StatusFinalizing",
        "IntegrityCheckFailed",
        "GameExecutable",
        "InstallReadme",
    ):
        if f"{language}.{message}=" not in text:
            raise SystemExit(
                f"WINDOWS INSTALLER VALIDATION FAILED: missing {language}.{message} localized UI text"
            )

asset = Path("installer/assets/deadonion_wizard.png")
if not asset.is_file():
    raise SystemExit("WINDOWS INSTALLER VALIDATION FAILED: branded wizard image is missing")
with asset.open("rb") as stream:
    header = stream.read(24)
if len(header) != 24 or header[:8] != b"\x89PNG\r\n\x1a\n":
    raise SystemExit("WINDOWS INSTALLER VALIDATION FAILED: branded wizard image is not a valid PNG")
width, height = struct.unpack(">II", header[16:24])
if (width, height) != (164, 314):
    raise SystemExit(
        f"WINDOWS INSTALLER VALIDATION FAILED: wizard image must be 164x314, got {width}x{height}"
    )

if "user:// settings and save slots" not in text:
    raise SystemExit("WINDOWS INSTALLER VALIDATION FAILED: save-preservation rationale missing")

integration = Path("tests/windows_installer_integration.ps1")
if integration.exists():
    test_text = integration.read_text(encoding="utf-8")
    for marker in (
        "DiskSpaceFailureInstallerPath",
        "IntegrityFailureInstallerPath",
        "ExpectedGameExeSHA256",
        "ExpectedReadmeSHA256",
        '"/LANG=$language"',
        "DEADONION: disk space check rejected",
        "DEADONION: integrity check FAILED game EXE",
        "settingsHashFinal",
    ):
        if marker not in test_text:
            raise SystemExit(
                f"WINDOWS INSTALLER VALIDATION FAILED: integration test missing {marker}"
            )

print("WINDOWS INSTALLER VALIDATION: PASS")
