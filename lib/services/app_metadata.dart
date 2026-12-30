// Single source of truth for the app's identity, build metadata, and version
// constants. Diagnostics, support submissions, the startup report, the opt-in
// app-data upload, and the in-app Privacy Policy all read from here.

/// Human-readable app name used in diagnostics and contact submissions.
const String appDisplayName = 'Square Number';

/// Publisher reported with every build.
const String appDeveloper = 'Stefan Ronnkvist';

/// Android applicationId and package name used by every store listing.
const String appPackageName = 'com.stefanronnkvist.paid.squarenumber';

/// Returns a full reverse-DNS id, rejecting placeholders such as com.example.*.
String resolveFullPackageName(String candidate) {
  final String trimmed = candidate.trim();
  final bool valid =
      trimmed.contains('.') &&
      trimmed.isNotEmpty &&
      !trimmed.startsWith('com.example.');
  return valid ? trimmed : appPackageName;
}

/// Returns the build date as YYYY-MM-DD.
///
/// CI or release tooling can override this with
/// `--dart-define=BUILD_DATE=YYYY-MM-DD`.
String resolveBuildDate() {
  const String override = String.fromEnvironment('BUILD_DATE');
  if (override.isNotEmpty) {
    return override;
  }

  final DateTime now = DateTime.now();
  final String month = now.month.toString().padLeft(2, '0');
  final String day = now.day.toString().padLeft(2, '0');
  return '${now.year}-$month-$day';
}

/// Semantic version of the packaging targets. `scripts/bump-version.ps1`
/// rewrites these together with pubspec.yaml and android/local.properties.
const String appVersion = '0.1.91';
const String appBuildNumber = '92';

/// Android's combined semantic version and build number.
const String appAabVersion = '$appVersion+$appBuildNumber';

/// Windows Store's required four-part package version.
/// The Store reserves the fourth (revision) part and requires it to be 0,
/// and the first part cannot be 0, so this is `<major><minor>.<patch>.<build>.0`.
const String appMsixVersion = '1.91.92.0';
