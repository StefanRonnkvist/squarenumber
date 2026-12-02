// Build metadata shared with diagnostics and contact submissions.

/// Android applicationId and package name used by every store listing.
const String appPackageName = 'com.stefanronnkvist.paid.squarenumber';

/// Human-readable app name shown in the privacy policy header.
const String appDisplayName = 'Square Number';

/// Date format used for the privacy policy effective date (month/day/year).
const String appEffectiveDateFormat = 'MM/dd/yyyy';

/// Build date stamped into the binary by the release scripts.
///
/// `lib/features/legal/widgets/privacy_policy_tab.dart` shows this as the
/// policy's "Effective Date", so the date always matches the build instead of
/// being hardcoded. Every ship script passes
/// `--dart-define=SQN_BUILD_DATE=MM/dd/yyyy`; when the define is absent (plain
/// `flutter run`, tests, ad-hoc builds) the current date is used.
const String _buildDateDefine = String.fromEnvironment('SQN_BUILD_DATE');

/// Resolves the date the running build was produced, formatted as
/// `MM/dd/yyyy`. [now] overrides the fallback clock for tests.
String resolveBuildDate({DateTime? now}) {
  final String define = _buildDateDefine.trim();
  final DateTime? parsedDefine = _parseBuildDate(define);
  if (parsedDefine != null) {
    return formatBuildDate(parsedDefine);
  }

  return formatBuildDate(now ?? DateTime.now());
}

/// Formats [date] as the policy's `MM/dd/yyyy` effective date.
String formatBuildDate(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '$month/$day/${date.year}';
}

/// Parses the build-date define, accepting `MM/dd/yyyy` as written by the
/// release scripts and `yyyy-MM-dd` for hand-written values.
DateTime? _parseBuildDate(String raw) {
  if (raw.isEmpty) {
    return null;
  }

  final List<String> parts = raw.split(RegExp(r'[/\-]'));
  if (parts.length != 3) {
    return null;
  }

  final int? first = int.tryParse(parts[0]);
  final int? second = int.tryParse(parts[1]);
  final int? third = int.tryParse(parts[2]);
  if (first == null || second == null || third == null) {
    return null;
  }

  if (first > 31) {
    return DateTime(first, second, third);
  }
  return DateTime(third, first, second);
}

/// Semantic version of the packaging targets. `scripts/bump-version.ps1`
/// rewrites these together with pubspec.yaml, android/local.properties, and
/// the README version table.
const String appVersion = '0.1.79';
const String appBuildNumber = '80';

/// Android's combined semantic version and build number.
const String appAabVersion = '$appVersion+$appBuildNumber';

/// Windows Store's required four-part package version.
const String appMsixVersion = '0.1.79.80';
