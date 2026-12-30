# Shared helpers for the Square Number release scripts. Dot-source this file:
#   . (Join-Path $PSScriptRoot 'common.ps1')
#
# Each helper previously lived, near-verbatim, in several scripts. Keeping one
# copy means a change to version parsing or path cleanup lands everywhere.

$script:RepoRoot = Split-Path -Parent $PSScriptRoot

function Get-PubspecVersion {
    <#
    Reads `version: x.y.z+n` from pubspec.yaml.
    Returns a hashtable with Name (x.y.z), BuildNumber (n), and MsixVersion
    (`x.y.z.0`, the four-part Windows packaging value).

    The Microsoft Store reserves the fourth (revision) part of a package
    version and requires it to be 0, and the first part cannot be 0 when the
    major version is 0, so the major version is folded into the leading part
    (0.1.89+90 -> 1.89.90.0).
    #>
    param(
        [string]$PubspecPath = (Join-Path $script:RepoRoot 'pubspec.yaml')
    )

    if (-not (Test-Path $PubspecPath)) {
        throw "pubspec.yaml not found at: $PubspecPath"
    }

    $line = Select-String -Path $PubspecPath -Pattern '^version\s*:\s*(\S+)' |
        Select-Object -First 1
    if (-not $line) {
        throw 'version not found in pubspec.yaml'
    }

    $value = $line.Matches[0].Groups[1].Value
    if ($value -notmatch '^([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)$') {
        throw "Expected version format x.y.z+n in pubspec.yaml, found: $value"
    }

    $name = $Matches[1]
    $build = $Matches[2]
    return @{
        Name        = $name
        BuildNumber = $build
        MsixVersion = Get-StoreMsixVersion -Name $name -BuildNumber $build
    }
}

function Get-StoreMsixVersion {
    <#
    Converts a Flutter `x.y.z+n` version into the four-part MSIX version the
    Microsoft Store accepts: the fourth (revision) part must be 0, and the
    first part cannot be 0. When the major version is 0 it is folded into the
    leading part (0.1.89+90 -> 1.89.90.0).
    #>
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name,
        [Parameter(Mandatory = $true)]
        [string]$BuildNumber
    )

    $parts = $Name.Split('.')
    return ConvertTo-StoreMsixVersion -Major ([int]$parts[0]) -Minor ([int]$parts[1]) -Patch ([int]$parts[2]) -Build ([int]$BuildNumber)
}

function ConvertTo-StoreMsixVersion {
    param(
        [Parameter(Mandatory = $true)]
        [int]$Major,
        [Parameter(Mandatory = $true)]
        [int]$Minor,
        [Parameter(Mandatory = $true)]
        [int]$Patch,
        [Parameter(Mandatory = $true)]
        [int]$Build
    )

    if ($Major -eq 0) {
        $leading = $Minor
        $Minor = $Patch
        $Patch = $Build
    }
    else {
        $leading = $Major
    }
    if ($leading -eq 0) {
        $leading = 1
    }
    return "$leading.$Minor.$Patch.0"
}

function Remove-PathRobust {
    <#
    Hard-deletes a directory that Windows often keeps locked after a build
    (read-only attributes, lingering file handles). Retries with the cmd
    fallback because it can remove paths PowerShell cannot.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,
        [int]$MaxAttempts = 5
    )

    if (-not (Test-Path $Path)) {
        return
    }

    for ($attempt = 1; $attempt -le $MaxAttempts; $attempt++) {
        if (Test-Path $Path) {
            attrib -R "$Path\*" /S /D 2>$null
        }

        try {
            Remove-Item -Recurse -Force $Path -ErrorAction Stop
        }
        catch {
            cmd /c "rmdir /s /q `"$Path`"" | Out-Null
        }

        if (-not (Test-Path $Path)) {
            return
        }

        Start-Sleep -Milliseconds (250 * $attempt)
    }

    Write-Warning "Failed to fully remove path after retries: $Path"
}
