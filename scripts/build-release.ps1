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


switch ($Target) {
    'apk' {
        flutter build apk --release --build-name $buildName --build-number $buildNumber
    }
    'appbundle' {
        flutter build appbundle --release --build-name $buildName --build-number $buildNumber
    }
    'msix' {
        # msix forwards --windows-build-args to `flutter build windows`.
        dart run msix:create --version $msixVersion --windows-build-args="--build-name $buildName --build-number $buildNumber"
    }
}
