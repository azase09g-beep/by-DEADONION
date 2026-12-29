# DEADONION — Windows 11 installer

The Windows workflow exports and validates the self-contained x64 game, then compiles the Inno Setup installer on a Windows runner.

## Installer appearance and progress
- A custom dark-fantasy pixel-art shrine panel carries the DEADONION onion relic motif on the welcome and finish pages.
- The modern Inno Setup wizard keeps its built-in extraction progress bar. A localized status line displays the current install stage and percentage while files are being written.
- English and Russian are available in the setup language selector. The completion page explains how to launch the game and reminds the player that settings and saves remain in the Windows user profile.

## Installer safety and integrity
- Installs per-user under %LOCALAPPDATA%/Programs/DEADONION; administrator rights are not required.
- Checks the selected destination drive before installation. Setup requires at least 250 MB of free space; if the check cannot be completed or space is insufficient, installation is blocked with a localized explanation.
- The installer compiler calculates SHA-256 values for the game executable and README from the exact build package. Immediately after each file is copied, Setup hashes the installed file and compares it with the embedded expected value. A mismatch is logged and installation stops.
- Adds a Start Menu shortcut and creates a Desktop shortcut by default; the shortcut task can be deselected in setup.
- Offers to launch the game after setup.
- Windows' standard Apps / Installed apps uninstaller removes installed program files and shortcuts.
- It deliberately does not delete Godot's user:// data in the user's AppData profile. Settings and save slots therefore survive uninstall/reinstall.

## Artifact
The Windows Actions workflow uploads DEADONION-Windows11-Installer-x64 for 30 days. This is separate from the portable ZIP artifact. No APK job is called or changed by this installer work.

## Automated Windows install/uninstall integration test

On the Windows CI runner, the workflow:
- silently installs and uninstalls in both English and Russian;
- verifies installed EXE and README SHA-256 values against the original build files;
- compiles a test-only installer with an intentionally incorrect EXE hash and confirms that integrity verification aborts setup;
- compiles a test-only setup variant with an intentionally impossible free-space requirement and confirms that installation is blocked before game files are created;
- checks that Desktop and Start Menu shortcuts exist and both point to the installed executable;
- checks that uninstall removes installed game files, the uninstaller and both shortcuts;
- verifies that a sentinel settings file under an isolated Godot user:// AppData location remains byte-for-byte unchanged.

The test uses an isolated temporary AppData directory and cleans up its test files. It does not launch or modify the game and does not create an APK. This is a Windows CI integration test; it is not a manual acceptance test on the user's own Windows 11 PC.
