param(
    [int]$PatchIncrement = 1,
    [switch]$NoGit
)

$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'common.ps1')

$pubspecPath = Join-Path $script:RepoRoot 'pubspec.yaml'

$lines = Get-Content -Path $pubspecPath
$versionUpdated = $false
$msixUpdated = $false
$major = 0
$minor = 0
$patch = 0
$build = 0
$newPatch = 0

for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = $lines[$i]

    if ($line -match '^version:\s*([0-9]+)\.([0-9]+)\.([0-9]+)\+([0-9]+)\s*$') {
        $major = [int]$Matches[1]
        $minor = [int]$Matches[2]
        $patch = [int]$Matches[3]
        $build = [int]$Matches[4] + 1
        $newPatch = $patch + $PatchIncrement
        $newVersion = "$major.$minor.$newPatch+$build"
        $lines[$i] = "version: $newVersion"
        $versionUpdated = $true
    }
    elseif ($line -match '^  msix_version:\s*([0-9]+)\.([0-9]+)\.([0-9]+)\.([0-9]+)\s*$') {
        $newMsixVersion = "$major.$minor.$newPatch.$build"
        if (-not $versionUpdated) {
            $newMsixVersion = "$major.$minor.$($patch + $PatchIncrement).$build"
        }
        $lines[$i] = "  msix_version: $newMsixVersion"
        $msixUpdated = $true
    }
}

if (-not $versionUpdated) {
    throw "Could not find a Flutter version line in pubspec.yaml"
}

if (-not $msixUpdated) {
    $newMsixVersion = "$major.$minor.$newPatch.$build"
    $lines += "msix_config:"
    $lines += "  msix_version: $newMsixVersion"
}

Set-Content -Path $pubspecPath -Value ($lines -join [Environment]::NewLine)

$androidPropsPath = Join-Path $script:RepoRoot 'android/local.properties'
if (Test-Path $androidPropsPath) {
    $androidLines = Get-Content -Path $androidPropsPath
    $versionNameUpdated = $false
    $versionCodeUpdated = $false

    for ($i = 0; $i -lt $androidLines.Count; $i++) {
        if ($androidLines[$i] -match '^flutter.versionName=') {
            $androidLines[$i] = "flutter.versionName=$major.$minor.$newPatch"
            $versionNameUpdated = $true
        }
        elseif ($androidLines[$i] -match '^flutter.versionCode=') {
            $androidLines[$i] = "flutter.versionCode=$build"
            $versionCodeUpdated = $true
        }
    }

    if (-not $versionNameUpdated) {
        $androidLines += "flutter.versionName=$major.$minor.$newPatch"
    }

    if (-not $versionCodeUpdated) {
        $androidLines += "flutter.versionCode=$build"
    }

    Set-Content -Path $androidPropsPath -Value ($androidLines -join [Environment]::NewLine)
}

$androidVersionName = "$major.$minor.$newPatch"
$androidVersionCode = $build
$msixVersion = "$major.$minor.$newPatch.$build"

# Keep the in-app metadata constants in sync with the build metadata.
$appMetadataPath = Join-Path $script:RepoRoot 'lib/services/app_metadata.dart'
if (Test-Path $appMetadataPath) {
    $metadata = Get-Content -Path $appMetadataPath -Raw
    $metadata = $metadata -replace "const String appVersion = '[^']*';", "const String appVersion = '$androidVersionName';"
    $metadata = $metadata -replace "const String appBuildNumber = '[^']*';", "const String appBuildNumber = '$androidVersionCode';"
    $metadata = $metadata -replace "const String appMsixVersion = '[^']*';", "const String appMsixVersion = '$msixVersion';"
    Set-Content -Path $appMetadataPath -Value $metadata -NoNewline
}

# Keep the Privacy Policy metadata (lib/app/app_metadata.dart) in step too so
# the dialog's Version row can never drift from pubspec.yaml. The anchored
# pattern is required: a silent miss here is how appVersion drifts.
$privacyMetadataPath = Join-Path $script:RepoRoot 'lib/app/app_metadata.dart'
if (Test-Path $privacyMetadataPath) {
    $privacyMetadata = Get-Content -Path $privacyMetadataPath -Raw
    $appVersionPattern = "(?m)^const\s+String\s+appVersion\s*=\s*'[^']*';"
    if ($privacyMetadata -notmatch $appVersionPattern) {
        throw "Could not find the appVersion constant in $privacyMetadataPath"
    }
    $privacyMetadata = $privacyMetadata -replace $appVersionPattern, "const String appVersion = '$major.$minor.$newPatch';"
    Set-Content -Path $privacyMetadataPath -Value $privacyMetadata -NoNewline
}

Write-Host "Flutter version: $androidVersionName+$androidVersionCode"
Write-Host "Android versionName: $androidVersionName"
Write-Host "Android versionCode: $androidVersionCode"
Write-Host "MSIX version: $msixVersion"

if (-not $NoGit) {
    $gitRoot = git -C $script:RepoRoot rev-parse --show-toplevel 2>$null
    if ($LASTEXITCODE -eq 0 -and $gitRoot) {
        $gitStatus = git -C $script:RepoRoot status --short
        if ($gitStatus) {
            git -C $script:RepoRoot add pubspec.yaml android/local.properties lib/services/app_metadata.dart lib/app/app_metadata.dart
            if ($LASTEXITCODE -eq 0) {
                git -C $script:RepoRoot commit -m "Bump app version to $major.$minor.$newPatch+$build" --no-verify
            }
        }
    }
}
