param(
  [switch]$KillFlutterProcesses
)

$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'common.ps1')

Set-Location $script:RepoRoot

# Stamp the build date so the privacy policy's "Effective Date" matches the
# binary that was produced (see resolveBuildDate in lib/app/app_metadata.dart).
$buildDateDefine = Get-BuildDateDefine
Write-Host "Build date define: $buildDateDefine"

if ($KillFlutterProcesses) {
  $names = @('java', 'dart', 'flutter', 'gradle', 'adb')
  foreach ($name in $names) {
    Get-Process -Name $name -ErrorAction SilentlyContinue |
      Stop-Process -Force -ErrorAction SilentlyContinue
  }
}

$pathsToReset = @(
  'ios/Flutter/ephemeral/Packages',
  'macos/Flutter/ephemeral/Packages',
  'linux/flutter/ephemeral/.plugin_symlinks',
  'windows/flutter/ephemeral/.plugin_symlinks',
  'macos/Flutter/ephemeral/.plugin_symlinks',
  'build/app/intermediates/merged_native_libs',
  'build/app/intermediates/assets/release/mergeReleaseAssets',
  'build/app/intermediates/incremental/packageRelease',
  'build/app/outputs/apk/release'
)

foreach ($path in $pathsToReset) {
  if (Test-Path $path) {
    Remove-PathRobust -Path $path
    Write-Host "Reset: $path"
  }
}

Write-Host 'Running: flutter pub get'
flutter pub get
if ($LASTEXITCODE -ne 0) {
  exit $LASTEXITCODE
}

Write-Host 'Running: flutter build apk --release'
flutter build apk --release --dart-define=$buildDateDefine
if ($LASTEXITCODE -ne 0) {
  exit $LASTEXITCODE
}
