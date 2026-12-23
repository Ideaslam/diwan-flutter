# Run Flutter for Android on a Windows computer.
#
# The "sodium" package compiles libsodium for Android, using bash and make.
# On Windows neither is on PATH by default, and the first bash that Windows
# finds is the one for WSL, which doesn't work here.  This script uses
# the bash from Git for Windows and the make from the Android NDK.
#
# It also turns off Flutter's support for desktop apps.  With that on,
# Flutter makes symbolic links for the desktop plugins, and stops if
# Windows doesn't have Developer Mode enabled.
#
# It turns off Kotlin's incremental compiling too, because that fails
# when this repo and Flutter's package cache are on different drives.
#
# These settings apply only to the command that this script runs.
#
# Usage, from the root of the repo:
#   powershell -ExecutionPolicy Bypass -File tools\flutter-android.ps1 build apk
#   powershell -ExecutionPolicy Bypass -File tools\flutter-android.ps1 run

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot

function Exit-WithMessage($message) {
    [Console]::Error.WriteLine("flutter-android.ps1: $message")
    exit 1
}

# Git's own folder, from either Git\cmd\git.exe or Git\bin\git.exe.
$git = Get-Command git.exe -ErrorAction SilentlyContinue | Select-Object -First 1
$gitBin = if ($git) { Join-Path (Split-Path (Split-Path $git.Source)) 'bin' }
if (-not $gitBin -or -not (Test-Path (Join-Path $gitBin 'bash.exe'))) {
    Exit-WithMessage 'Git Bash was not found. Install Git for Windows: https://git-scm.com/install/windows'
}

$sdk = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, "$env:LOCALAPPDATA\Android\Sdk") |
    Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if (-not $sdk) {
    Exit-WithMessage 'The Android SDK was not found. Install Android Studio, or set ANDROID_HOME.'
}

$make = Get-ChildItem "$sdk\ndk\*\prebuilt\windows-x86_64\bin\make.exe" -ErrorAction SilentlyContinue |
    Sort-Object { [version]($_.FullName.Substring("$sdk\ndk\".Length) -split '\\')[0] } |
    Select-Object -Last 1
if (-not $make) {
    Exit-WithMessage "No Android NDK was found in $sdk. Install one in Android Studio: SDK Manager > SDK Tools > NDK."
}

# Prefer the Flutter that this checkout already uses.
$flutter = $null
$properties = Join-Path $root 'android\local.properties'
if (Test-Path $properties) {
    $line = Select-String -Path $properties -Pattern '^flutter\.sdk=(.+)$' | Select-Object -First 1
    if ($line) {
        $path = $line.Matches[0].Groups[1].Value.Trim() -replace '\\\\', '\' -replace '\\:', ':'
        $candidate = Join-Path $path 'bin\flutter.bat'
        if (Test-Path $candidate) { $flutter = $candidate }
    }
}
if (-not $flutter) {
    $command = Get-Command flutter.bat -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $command) { Exit-WithMessage 'Flutter was not found. Add its bin folder to PATH.' }
    $flutter = $command.Source
}

$oldPath = $env:PATH
$oldWindows = $env:FLUTTER_WINDOWS
$oldLinux = $env:FLUTTER_LINUX
$oldGradleOpts = $env:GRADLE_OPTS
$env:PATH = "$gitBin;$($make.DirectoryName);$oldPath"
$env:FLUTTER_WINDOWS = 'false'
$env:FLUTTER_LINUX = 'false'
$env:GRADLE_OPTS = "$oldGradleOpts -Dorg.gradle.project.kotlin.incremental=false".Trim()
Push-Location $root
$code = 1
try {
    & $flutter @args
    $code = $LASTEXITCODE
} finally {
    Pop-Location
    $env:PATH = $oldPath
    $env:FLUTTER_WINDOWS = $oldWindows
    $env:FLUTTER_LINUX = $oldLinux
    $env:GRADLE_OPTS = $oldGradleOpts
}
exit $code
