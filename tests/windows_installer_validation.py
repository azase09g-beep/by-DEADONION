#!/usr/bin/env python3
"""Static safety checks for the Windows installer definition."""
from pathlib import Path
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
if "user:// settings and save slots" not in text:
    raise SystemExit("WINDOWS INSTALLER VALIDATION FAILED: save-preservation rationale missing")
print("WINDOWS INSTALLER VALIDATION: PASS")
