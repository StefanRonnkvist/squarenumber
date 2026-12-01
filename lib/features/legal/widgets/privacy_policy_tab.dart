import 'package:material_ui/material_ui.dart';
import 'package:squarenumber/app/app_metadata.dart';

/// Legal tab showing the privacy policy adapted from
/// https://privacy.stefanronnkvist.com/ for this app.
class PrivacyPolicyTab extends StatelessWidget {
  const PrivacyPolicyTab({
    super.key,
    this.usePageScaffold = true,
    this.showHeading = true,
    this.effectiveDate,
  });

  /// When false, the caller already provides a Scaffold (e.g. a pushed
  /// full-screen dialog page), so only the scrollable policy body is built.
  final bool usePageScaffold;

  /// When false, the leading title is omitted because the surrounding tab
  /// already labels the section (avoids a duplicated heading).
  final bool showHeading;

  /// Overrides the effective date. When null it is derived from the running
  /// build, so it always matches the date the binary was produced.
  final String? effectiveDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headingColor = isDark
        ? const Color(0xFFE6E1E5)
        : const Color(0xFF1C1B1F);
    final bodyColor = isDark
        ? const Color(0xFFCAC4D0)
        : const Color(0xFF49454F);
    final effectiveDate = this.effectiveDate ?? resolveBuildDate();

    final body = SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showHeading) ...[
              Text(
                'Privacy Policy and Warranty for Square Number',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: headingColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              'App: $appDisplayName\nPackage: $appPackageName\n'
              'Effective Date: $effectiveDate',
              style: theme.textTheme.bodyMedium?.copyWith(color: bodyColor),
            ),
            const SizedBox(height: 24),
            _section(
              'Information Collection',
              'Square Number does not require an account and does not collect '
                  'personal information on its own. Scores, settings, and game '
                  'state are stored locally on your device only. If you contact '
                  'the developer through the in-app contact form or related '
                  'website, you may provide information such as your name, email '
                  'address, and the contents of your message.',
              theme,
              headingColor,
              bodyColor,
            ),
            _section(
              'How Information Is Used',
              'Information you provide is used to respond to inquiries, maintain '
                  'Square Number, and improve its content and functionality.',
              theme,
              headingColor,
              bodyColor,
            ),
            _section(
              'Information Sharing',
              'Personal information is not sold or rented. It may be disclosed '
                  'when required by law or when necessary to protect the app and '
                  'its users.',
              theme,
              headingColor,
              bodyColor,
            ),
            _section(
              'Third-Party Services',
              'Square Number may link to or use third-party services. Their '
                  'privacy practices are governed by their own policies.',
              theme,
              headingColor,
              bodyColor,
            ),
            _section(
              'Warranty Disclaimer',
              'Square Number and its content are provided as is, without '
                  'warranties of any kind. Availability, accuracy, and fitness '
                  'for a particular purpose are not guaranteed.',
              theme,
              headingColor,
              bodyColor,
            ),
            _section(
              'Policy Changes',
              'This policy may be updated periodically. Any changes will be '
                  'shown in this tab with a revised effective date.',
              theme,
              headingColor,
              bodyColor,
            ),
            const SizedBox(height: 24),
            Text(
              'Source: https://privacy.stefanronnkvist.com/',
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
    String title,
    String body,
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
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: headingColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(color: bodyColor),
          ),
        ],
      ),
    );
  }
}
