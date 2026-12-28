# DEADONION — Windows 11 installer

The Windows workflow first exports and validates the self-contained x64 game, then compiles an Inno Setup installer on a Windows runner.

## Installer behavior
- Installs per-user under \`%LOCALAPPDATA%\\Programs\\DEADONION\`; administrator rights are not required.
- Offers English and Russian setup languages. The language is selected from Windows UI language when possible, and the language dialog lets the user override it.
- Checks the selected destination drive before installation. Setup requires at least 250 MB of free space; if the check cannot be completed or the space is insufficient, installation is blocked with a localized explanation.
- Adds a Start Menu shortcut and creates a Desktop shortcut by default; the shortcut task can be deselected in setup.
- Offers to launch the game after setup.
- Shows a localized completion screen explaining how to launch the game and that settings/save slots remain in the Windows user profile.
- Windows' standard Apps / Installed apps uninstaller removes the installed program and shortcuts.
- It deliberately does not delete Godot's \`user://\` data in the user's AppData profile. Settings and save slots therefore survive uninstall/reinstall.

## Artifact
The Windows Actions workflow uploads \`DEADONION-Windows11-Installer-x64\` for 30 days. This is separate from the portable ZIP artifact. No APK job is called or changed by this installer work.

## Validation boundary
CI validates the installer definition and compiles the setup executable. It runs automated install/uninstall checks on a Windows CI runner; it does not replace a final interactive acceptance test on the user's own Windows 11 PC.

## Automated Windows install/uninstall integration test

On the Windows CI runner, after compiling the normal setup executable, the workflow:
- silently installs and uninstalls in both English and Russian;
- checks the game executable, README and uninstaller during installation;
- checks that Desktop and Start Menu shortcuts exist and both point to the installed executable;
- checks that uninstall removes the installed game files, uninstaller and both shortcuts;
- verifies that a sentinel settings file under an isolated Godot \`user://\` AppData location remains byte-for-byte unchanged;
- compiles a test-only setup variant with an intentionally impossible free-space requirement and verifies that the installer blocks installation before creating game files.

The test uses an isolated temporary AppData directory and cleans up its test files. It does not launch or modify the game and does not create an APK. This is a Windows CI integration test; it is not a manual acceptance test on the user's own PC.
