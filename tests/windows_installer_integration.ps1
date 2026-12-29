param(
    [Parameter(Mandatory = $true)]
    [string]$InstallerPath,

    [Parameter(Mandatory = $true)]
    [string]$DiskSpaceFailureInstallerPath,

    [Parameter(Mandatory = $true)]
    [string]$IntegrityFailureInstallerPath,

    [Parameter(Mandatory = $true)]
    [string]$ExpectedGameExeSHA256,

    [Parameter(Mandatory = $true)]
    [string]$ExpectedReadmeSHA256
)

$ErrorActionPreference = "Stop"
$installer = (Resolve-Path -LiteralPath $InstallerPath).Path
$diskSpaceFailureInstaller = (Resolve-Path -LiteralPath $DiskSpaceFailureInstallerPath).Path
$integrityFailureInstaller = (Resolve-Path -LiteralPath $IntegrityFailureInstallerPath).Path
$testRoot = Join-Path $env:RUNNER_TEMP "deadonion-installer-integration"
$appDataRoot = Join-Path $testRoot "isolated-appdata"
$settingsDir = Join-Path $appDataRoot "Godot\app_userdata\DEADONION"
$settingsFile = Join-Path $settingsDir "deadonion_settings.cfg"
$desktop = [Environment]::GetFolderPath("Desktop")
$programs = [Environment]::GetFolderPath("Programs")
$desktopShortcut = Join-Path $desktop "DEADONION.lnk"
$startShortcut = Join-Path $programs "DEADONION\DEADONION.lnk"
$originalAppData = $env:APPDATA

function Assert-Exists([string]$Path, [string]$Message) {
    if (!(Test-Path -LiteralPath $Path)) { throw $Message }
}
function Assert-Missing([string]$Path, [string]$Message) {
    if (Test-Path -LiteralPath $Path) { throw $Message }
}
function Assert-ShortcutTargetsGame([string]$ShortcutPath, [string]$GamePath) {
    Assert-Exists $ShortcutPath "Shortcut was not created: $ShortcutPath"
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($ShortcutPath)
    if ([IO.Path]::GetFullPath($shortcut.TargetPath) -ne [IO.Path]::GetFullPath($GamePath)) {
        throw "Shortcut target is incorrect: $ShortcutPath -> $($shortcut.TargetPath)"
    }
}

try {
    Remove-Item -LiteralPath $testRoot -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force -Path $settingsDir | Out-Null
    $sentinel = @'
[graphics]
quality="HIGH"
[installer_test]
preserve_me="DEADONION_USER_DATA_SENTINEL"
'@
    Set-Content -LiteralPath $settingsFile -Value $sentinel -Encoding UTF8
    $settingsHashBefore = (Get-FileHash -LiteralPath $settingsFile -Algorithm SHA256).Hash
    $env:APPDATA = $appDataRoot

    foreach ($language in @("en", "ru")) {
        $installDir = Join-Path $testRoot "installed-game-$language"
        $uninstaller = Join-Path $installDir "unins000.exe"
        $gameExe = Join-Path $installDir "DEADONION.exe"
        $readme = Join-Path $installDir "README-Windows11.txt"
        $installLog = Join-Path $testRoot "install-$language.log"
        $uninstallLog = Join-Path $testRoot "uninstall-$language.log"

        Write-Host "INSTALLER TEST: silent install ($language)"
        $installArgs = @(
            "/VERYSILENT",
            "/SUPPRESSMSGBOXES",
            "/NORESTART",
            "/LANG=$language",
            "/TASKS=desktopicon",
            "/DIR=$installDir",
            "/LOG=$installLog"
        )
        $process = Start-Process -FilePath $installer -ArgumentList $installArgs -Wait -PassThru
        if ($process.ExitCode -ne 0) {
            throw "Installer ($language) exited with code $($process.ExitCode)"
        }

        Assert-Exists $gameExe "Installed game executable is missing ($language)."
        Assert-Exists $readme "Installed README is missing ($language)."
        Assert-Exists $uninstaller "Standard uninstaller is missing ($language)."

        $installedGameHash = (Get-FileHash -LiteralPath $gameExe -Algorithm SHA256).Hash
        if ($installedGameHash -ne $ExpectedGameExeSHA256) {
            throw "Installed game executable SHA-256 mismatch ($language): expected $ExpectedGameExeSHA256, actual $installedGameHash"
        }
        $installedReadmeHash = (Get-FileHash -LiteralPath $readme -Algorithm SHA256).Hash
        if ($installedReadmeHash -ne $ExpectedReadmeSHA256) {
            throw "Installed README SHA-256 mismatch ($language): expected $ExpectedReadmeSHA256, actual $installedReadmeHash"
        }
        Write-Host "INSTALLER TEST: installed EXE and README SHA-256 verified ($language)"

        Assert-ShortcutTargetsGame $desktopShortcut $gameExe
        Assert-ShortcutTargetsGame $startShortcut $gameExe

        Write-Host "INSTALLER TEST: uninstall ($language)"
        $uninstallArgs = @(
            "/VERYSILENT",
            "/SUPPRESSMSGBOXES",
            "/NORESTART",
            "/LOG=$uninstallLog"
        )
        $process = Start-Process -FilePath $uninstaller -ArgumentList $uninstallArgs -Wait -PassThru
        if ($process.ExitCode -ne 0) {
            throw "Uninstaller ($language) exited with code $($process.ExitCode)"
        }

        Assert-Missing $gameExe "Game executable remains after uninstall ($language)."
        Assert-Missing $readme "Installed README remains after uninstall ($language)."
        Assert-Missing $uninstaller "Uninstaller remains after uninstall ($language)."
        Assert-Missing $desktopShortcut "Desktop shortcut remains after uninstall ($language)."
        Assert-Missing $startShortcut "Start Menu shortcut remains after uninstall ($language)."
        if (Test-Path -LiteralPath $installDir) {
            $remainingFiles = @(Get-ChildItem -LiteralPath $installDir -Force)
            if ($remainingFiles.Count -gt 0) {
                throw "Installed program directory still contains files after uninstall ($language): $($remainingFiles.Name -join ', ')"
            }
        }

        Assert-Exists $settingsFile "Godot user:// settings were removed by uninstall ($language)."
        $settingsHashAfter = (Get-FileHash -LiteralPath $settingsFile -Algorithm SHA256).Hash
        if ($settingsHashAfter -ne $settingsHashBefore) {
            throw "Godot user:// settings file changed during uninstall ($language)."
        }
    }

    Write-Host "INSTALLER TEST: corrupted expected SHA-256 must stop setup"
    $integrityInstallDir = Join-Path $testRoot "must-fail-integrity"
    $integrityLog = Join-Path $testRoot "integrity-rejection.log"
    $integrityArgs = @(
        "/VERYSILENT",
        "/SUPPRESSMSGBOXES",
        "/NORESTART",
        "/LANG=en",
        "/DIR=$integrityInstallDir",
        "/LOG=$integrityLog"
    )
    $process = Start-Process -FilePath $integrityFailureInstaller -ArgumentList $integrityArgs -Wait -PassThru
    Assert-Exists $integrityLog "Integrity rejection test did not produce an installer log."
    $integrityLogText = Get-Content -LiteralPath $integrityLog -Raw
    if ($integrityLogText -notmatch "DEADONION: integrity check FAILED game EXE") {
        throw "Installer did not detect the intentionally incorrect expected game SHA-256. Exit code: $($process.ExitCode)"
    }
    if ($integrityLogText -match "DEADONION: integrity check PASS game EXE") {
        throw "Installer logged a successful game integrity check for an intentionally incorrect expected SHA-256."
    }
    if ($process.ExitCode -eq 0) {
        throw "Installer did not return a failure exit code after the SHA-256 mismatch."
    }

    Write-Host "INSTALLER TEST: insufficient disk-space guard"
    $blockedInstallDir = Join-Path $testRoot "must-not-install"
    $diskSpaceLog = Join-Path $testRoot "disk-space-rejection.log"
    $diskArgs = @(
        "/VERYSILENT",
        "/SUPPRESSMSGBOXES",
        "/NORESTART",
        "/LANG=en",
        "/DIR=$blockedInstallDir",
        "/LOG=$diskSpaceLog"
    )
    $process = Start-Process -FilePath $diskSpaceFailureInstaller -ArgumentList $diskArgs -Wait -PassThru
    Assert-Exists $diskSpaceLog "Disk-space rejection test did not produce an installer log."
    $diskLogText = Get-Content -LiteralPath $diskSpaceLog -Raw
    if ($diskLogText -notmatch "DEADONION: disk space check rejected") {
        throw "Insufficient disk-space guard did not reject the intentionally constrained install. Exit code: $($process.ExitCode)"
    }
    Assert-Missing (Join-Path $blockedInstallDir "DEADONION.exe") "Game executable was installed despite the disk-space rejection."
    Assert-Missing (Join-Path $blockedInstallDir "unins000.exe") "Uninstaller was created despite the disk-space rejection."

    Assert-Exists $settingsFile "Godot user:// settings were removed during integration testing."
    $settingsHashFinal = (Get-FileHash -LiteralPath $settingsFile -Algorithm SHA256).Hash
    if ($settingsHashFinal -ne $settingsHashBefore) {
        throw "Godot user:// settings changed during integration testing."
    }

    Write-Host "WINDOWS INSTALLER INTEGRATION: PASS"
    Write-Host "Verified English and Russian setup, installed-file SHA-256, rejection of an incorrect checksum, Desktop and Start Menu shortcut targets, insufficient-space rejection, clean uninstall, and preserved user:// settings."
}
catch {
    Write-Host "WINDOWS INSTALLER INTEGRATION: FAIL"
    Write-Host $_
    foreach ($log in @(
        (Join-Path $testRoot "install-en.log"),
        (Join-Path $testRoot "uninstall-en.log"),
        (Join-Path $testRoot "install-ru.log"),
        (Join-Path $testRoot "uninstall-ru.log"),
        (Join-Path $testRoot "integrity-rejection.log"),
        (Join-Path $testRoot "disk-space-rejection.log")
    )) {
        if (Test-Path -LiteralPath $log) {
            Write-Host "----- $log -----"
            Get-Content -LiteralPath $log
        }
    }
    throw
}
finally {
    $env:APPDATA = $originalAppData
    Remove-Item -LiteralPath $testRoot -Recurse -Force -ErrorAction SilentlyContinue
}
