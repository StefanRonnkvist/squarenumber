/// Static metadata about the running app build, shown in the Privacy Policy
/// tile.
library;

/// Programmer shown in the Privacy Policy tile.
const String appDeveloper = 'Stefan Ronnkvist';

/// Reverse-DNS package identifier (Android applicationId / iOS bundle id).
const String appPackageName = 'com.stefanronnkvist.paid.squarenumber';

/// Version as published (keep in sync with pubspec.yaml `version:` x.y.z+n).
///
/// `scripts/bump-version.ps1` rewrites this constant together with
/// pubspec.yaml and lib/services/app_metadata.dart.
const String appVersion = '0.1.87';

/// Date the binary was produced, YYYY-MM-DD.
///
/// Override in CI with `--dart-define=BUILD_DATE=2026-12-01`; when absent the
/// current date is used, which for normal local/CI builds is the build date.
String resolveBuildDate() {
  const override = String.fromEnvironment('BUILD_DATE');
  if (override.isNotEmpty) return override;
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  final day = now.day.toString().padLeft(2, '0');
  return '${now.year}-$month-$day';
}
