param(
    [Parameter(Mandatory = $true)]
    [string]$InstallerPath
)

$ErrorActionPreference = "Stop"
$installer = (Resolve-Path -LiteralPath $InstallerPath).Path
$testRoot = Join-Path $env:RUNNER_TEMP "deadonion-installer-integration"
$installDir = Join-Path $testRoot "installed-game"
$appDataRoot = Join-Path $testRoot "isolated-appdata"
$settingsDir = Join-Path $appDataRoot "Godot\app_userdata\DEADONION"
$settingsFile = Join-Path $settingsDir "deadonion_settings.cfg"
$desktop = [Environment]::GetFolderPath("Desktop")
$programs = [Environment]::GetFolderPath("Programs")
$desktopShortcut = Join-Path $desktop "DEADONION.lnk"
$startShortcut = Join-Path $programs "DEADONION\DEADONION.lnk"
$uninstaller = Join-Path $installDir "unins000.exe"
$originalAppData = $env:APPDATA

function Assert-Exists([string]$Path, [string]$Message) {
    if (!(Test-Path -LiteralPath $Path)) { throw $Message }
}
function Assert-Missing([string]$Path, [string]$Message) {
    if (Test-Path -LiteralPath $Path) { throw $Message }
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

    Write-Host "INSTALLER TEST: silent install"
    $installArgs = @("/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART", "/TASKS=desktopicon", "/DIR=$installDir", "/LOG=$(Join-Path $testRoot 'install.log')")
    $process = Start-Process -FilePath $installer -ArgumentList $installArgs -Wait -PassThru
    if ($process.ExitCode -ne 0) { throw "Installer exited with code $($process.ExitCode)" }

    $gameExe = Join-Path $installDir "DEADONION.exe"
    Assert-Exists $gameExe "Installed game executable is missing."
    Assert-Exists (Join-Path $installDir "README-Windows11.txt") "Installed README is missing."
    Assert-Exists $uninstaller "Standard uninstaller is missing."
    Assert-Exists $desktopShortcut "Desktop shortcut was not created."
    Assert-Exists $startShortcut "Start Menu shortcut was not created."

    $shell = New-Object -ComObject WScript.Shell
    foreach ($shortcutPath in @($desktopShortcut, $startShortcut)) {
        $shortcut = $shell.CreateShortcut($shortcutPath)
        if ([IO.Path]::GetFullPath($shortcut.TargetPath) -ne [IO.Path]::GetFullPath($gameExe)) {
            throw "Shortcut target is incorrect: $shortcutPath -> $($shortcut.TargetPath)"
        }
    }

    Write-Host "INSTALLER TEST: uninstall"
    $process = Start-Process -FilePath $uninstaller -ArgumentList @("/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART", "/LOG=$(Join-Path $testRoot 'uninstall.log')") -Wait -PassThru
    if ($process.ExitCode -ne 0) { throw "Uninstaller exited with code $($process.ExitCode)" }

    Assert-Missing $gameExe "Game executable remains after uninstall."
    Assert-Missing (Join-Path $installDir "README-Windows11.txt") "Installed README remains after uninstall."
    Assert-Missing $desktopShortcut "Desktop shortcut remains after uninstall."
    Assert-Missing $startShortcut "Start Menu shortcut remains after uninstall."
    if (Test-Path -LiteralPath $installDir) {
        $remainingFiles = @(Get-ChildItem -LiteralPath $installDir -Force)
        if ($remainingFiles.Count -gt 0) {
            throw "Installed program directory still contains files after uninstall: $($remainingFiles.Name -join ', ')"
        }
    }
    Assert-Exists $settingsFile "Godot user:// settings were removed by uninstall."
    $settingsHashAfter = (Get-FileHash -LiteralPath $settingsFile -Algorithm SHA256).Hash
    if ($settingsHashAfter -ne $settingsHashBefore) {
        throw "Godot user:// settings file changed during uninstall."
    }

    Write-Host "WINDOWS INSTALLER INTEGRATION: PASS"
    Write-Host "Verified install files, Desktop and Start Menu shortcut targets, clean uninstall, and preserved user:// settings."
}
catch {
    Write-Host "WINDOWS INSTALLER INTEGRATION: FAIL"
    Write-Host $_
    foreach ($log in @((Join-Path $testRoot "install.log"), (Join-Path $testRoot "uninstall.log"))) {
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
