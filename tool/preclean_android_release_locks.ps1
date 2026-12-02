# Clears locked Android release outputs before a shipping build. Safe to run
# any time: it kills lingering build daemons, then deletes only generated
# output folders. Android builds land in build/ (see android/build.gradle.kts,
# which redirects gradle's buildDirectory to ../../build).

$ErrorActionPreference = 'SilentlyContinue'

. (Join-Path $PSScriptRoot '..\scripts\common.ps1')

Set-Location $script:RepoRoot

Get-Process aapt2, dart, flutter, java, javaw, gradle, kotlin -ErrorAction SilentlyContinue |
    Stop-Process -Force -ErrorAction SilentlyContinue

$paths = @(
    'build\app\outputs\bundle\release'
    'build\app\outputs\flutter-apk'
    'build\app\outputs\apk\release'
    'build\app\intermediates'
    'windows\flutter\ephemeral\.plugin_symlinks'
)

foreach ($path in $paths) {
    Remove-PathRobust -Path $path
}
