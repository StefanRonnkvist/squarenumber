import 'package:material_ui/material_ui.dart';
import 'package:squarenumber/app/app_metadata.dart';
import 'package:squarenumber/features/legal/data/bundled_privacy_policy.dart';
import 'package:squarenumber/features/legal/models/privacy_policy_document.dart';
import 'package:squarenumber/features/legal/services/privacy_policy_loader.dart';

/// Legal tab showing the privacy policy read from
/// https://privacy.stefanronnkvist.com/.
///
/// The boot loader fills [document] from the published page; the bundled copy
/// is used until (or instead of) that fetch, so the tab is never empty.
class PrivacyPolicyTab extends StatelessWidget {
  const PrivacyPolicyTab({
    super.key,
    this.usePageScaffold = true,
    this.showHeading = true,
    this.effectiveDate,
    this.loader,
    this.document,
  });

  /// When false, the caller already provides a Scaffold (e.g. a pushed
  /// full-screen dialog page), so only the scrollable policy body is built.
  final bool usePageScaffold;

  /// When false, the leading title is omitted because the surrounding tab
  /// already labels the section (avoids a duplicated heading).
  final bool showHeading;

  /// Overrides the published effective date. When null the date read from the
  /// site is shown, falling back to the running build's date.
  final String? effectiveDate;

  /// Live policy source populated during boot. When null, a fixed [document]
  /// (or the bundled copy) is rendered.
  final PrivacyPolicyLoader? loader;

  /// Fixed policy content, mainly for tests and previews.
  final PrivacyPolicyDocument? document;

  @override
  Widget build(BuildContext context) {
    final loader = this.loader;
    if (loader == null) {
      return _buildBody(context, document ?? bundledPrivacyPolicy);
    }
    // Rebuilds once the boot fetch finishes so the tab upgrades from the
    // bundled copy to the published text without a manual refresh.
    return ListenableBuilder(
      listenable: loader,
      builder: (context, _) => _buildBody(context, loader.document),
    );
  }

  Widget _buildBody(BuildContext context, PrivacyPolicyDocument document) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headingColor = isDark
        ? const Color(0xFFE6E1E5)
        : const Color(0xFF1C1B1F);
    final bodyColor = isDark
        ? const Color(0xFFCAC4D0)
        : const Color(0xFF49454F);
    final effectiveDate = this.effectiveDate ??
        document.effectiveDateOr(resolveBuildDate());

    // Layout mirrors the published page: a large heading, the effective date,
    // then each section as a 19pt title followed by its body text.
    final body = SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showHeading) ...[
            Text(
              document.title,
              style: theme.textTheme.titleLarge?.copyWith(
                color: headingColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (!document.isOnline) ...[
            Text(
              'Showing ${document.sourceLabel}; the live policy could not be '
              'reached.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: bodyColor.withValues(alpha: 0.8),
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            'Effective Date: $effectiveDate',
            style: theme.textTheme.bodyMedium?.copyWith(color: bodyColor),
          ),
          const SizedBox(height: 16),
          for (final section in document.sections)
            _section(section, theme, headingColor, bodyColor),
          const SizedBox(height: 8),
          Text(
            'Source: ${PrivacyPolicyDocument.sourceUrl}',
            style: theme.textTheme.bodySmall?.copyWith(color: bodyColor),
          ),
        ],
      ),
    );

    // The caller supplies the chrome (AppBar/tab bar) when embedded; only the
    // standalone route needs its own Scaffold.
    if (!usePageScaffold) {
      return body;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: body,
    );
  }

  Widget _section(
    PrivacyPolicySection section,
    ThemeData theme,
    Color headingColor,
    Color bodyColor,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: headingColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            section.body,
            style: theme.textTheme.bodyMedium?.copyWith(color: bodyColor),
          ),
        ],
      ),
    );
  }
}
