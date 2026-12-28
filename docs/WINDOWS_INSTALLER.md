# DEADONION — Windows 11 installer

The Windows workflow first exports and validates the self-contained x64 game, then compiles an Inno Setup installer on a Windows runner.

## Installer behavior
- Installs per-user under `%LOCALAPPDATA%\\Programs\\DEADONION`; administrator rights are not required.
- Adds a Start Menu shortcut and creates a Desktop shortcut by default; the shortcut task can be deselected in setup.
- Offers to launch the game after setup.
- Windows' standard Apps / Installed apps uninstaller removes the installed program and shortcuts.
- It deliberately does not delete Godot's `user://` data in the user's AppData profile. Settings and save slots therefore survive uninstall/reinstall.

## Artifact
The Windows Actions workflow uploads `DEADONION-Windows11-Installer-x64` for 30 days. This is separate from the portable ZIP artifact. No APK job is called or changed by this installer work.

## Validation boundary
CI validates the installer definition and compiles the setup executable. It does not perform an interactive install/uninstall on a physical Windows 11 machine; that final UX check remains a manual acceptance test.

## Automated Windows install/uninstall integration test

On the Windows CI runner, after compiling the setup executable, the workflow silently installs it into a temporary directory and checks:
- the game executable, README and uninstaller are present;
- the Desktop and Start Menu shortcuts exist and both point to the installed executable;
- uninstall removes the installed game files and both shortcuts;
- a sentinel settings file under an isolated Godot `user://` AppData location remains byte-for-byte present after uninstall.

The test uses an isolated temporary AppData directory and cleans up its test files. It does not launch or modify the game and does not create an APK. This is a Windows CI integration test; it is not a manual acceptance test on the user's own PC.
