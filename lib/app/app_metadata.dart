// Build metadata used by diagnostics and contact submissions.

/// Android applicationId and package name used by every store listing.
const String appPackageName = 'com.stefanronnkvist.paid.squarenumber';

/// Human-readable app name used in diagnostics and contact submissions.
const String appDisplayName = 'Square Number';

/// Semantic version of the packaging targets. `scripts/bump-version.ps1`
/// rewrites these together with pubspec.yaml, android/local.properties, and
/// the README version table.
const String appVersion = '0.1.81';
const String appBuildNumber = '82';

/// Android's combined semantic version and build number.
const String appAabVersion = '$appVersion+$appBuildNumber';

/// Windows Store's required four-part package version.
const String appMsixVersion = '0.1.81.82';
