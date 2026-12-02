param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('apk', 'appbundle', 'msix')]
    [string]$Target
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'common.ps1')

Set-Location $script:RepoRoot

$version = Get-PubspecVersion
$buildName = $version.Name
$buildNumber = $version.BuildNumber
$msixVersion = $version.MsixVersion

# Stamp the build date so the privacy policy's "Effective Date" matches the
# binary that was produced (see resolveBuildDate in lib/app/app_metadata.dart).
$buildDateDefine = Get-BuildDateDefine
Write-Host "Build date define: $buildDateDefine"

switch ($Target) {
    'apk' {
        flutter build apk --release --build-name $buildName --build-number $buildNumber --dart-define=$buildDateDefine
    }
    'appbundle' {
        flutter build appbundle --release --build-name $buildName --build-number $buildNumber --dart-define=$buildDateDefine
    }
    'msix' {
        # msix forwards --windows-build-args to `flutter build windows`.
        dart run msix:create --version $msixVersion --windows-build-args="--build-name $buildName --build-number $buildNumber --dart-define=$buildDateDefine"
    }
}
