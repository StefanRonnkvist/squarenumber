import 'package:material_ui/material_ui.dart';
import '../services/app_metadata.dart';

/// Privacy Policy sections shown inside the app (title, body). No network
/// request is made; the text is bundled with the app.
///
/// Edited from the shared template to match Square Number's own data flows:
/// local device storage, the optional support form, the hosted-submission
/// viewer, and the optional app-data upload.
const List<(String, String)> privacyPolicySections = [
  (
    'Information Collection',
    'Square Number does not require an account. Your board, best score, score '
        'history, and settings are stored only on your device. Once per '
        'launch, the app posts only its app name, package name, developer '
        'name, and build date to the developer website. Contact details and '
        'app data are sent only when you choose to submit them.',
  ),
  (
    'Data Storage',
    'Game progress and scores stay local to your device in shared preferences '
        'and are not uploaded to a server or cloud service. Clearing the app '
        'data resets them. There is no automatic cloud sync.',
  ),
  (
    'Support Form',
    'When you send feedback or a bug report from the Information tab, the form '
        'posts your name, return email, question, and app/device diagnostics '
        '(package name, app version, build number, platform, orientation, '
        'layout, and timestamp) to contact.php. Sending requires an internet '
        'connection.',
  ),
  (
    'Hosted Submissions',
    'The Information tab loads a public submissions feed (submissions.csv) '
        'from the developer website and shows only entries that match this '
        'app\'s package name. No personal data is sent by this feature.',
  ),
  (
    'App Data Upload',
    'The Information tab offers an opt-in Upload App Data button. When you '
        'confirm, the app sends your saved best score, score history, and '
        'paused game snapshot as CSV, together with its app name, package '
        'name, developer name, and build date, to appdata.php. The result is '
        'listed publicly at appdata.csv. Nothing is sent until you confirm.',
  ),
  (
    'Third-Party Services',
    'No ads, analytics, crash reporting, or other third-party services are '
        'used. The only network requests are the startup report and the '
        'optional support, hosted-submission, and app-data features described '
        'above.',
  ),
  (
    'Warranty Disclaimer',
    'Square Number and its content are provided as is, without warranties of '
        'any kind. Availability, accuracy, and fitness for a particular '
        'purpose are not guaranteed.',
  ),
  (
    'Policy Changes',
    'This policy may be updated periodically. Any changes will be shown on '
        'this page with a revised effective date.',
  ),
];

/// Opens the Privacy Policy inside the app as a dialog over the current tab.
Future<void> showPrivacyPolicy(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final size = MediaQuery.sizeOf(dialogContext);
      return Dialog(
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(12),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 720,
            maxHeight: size.height - 24,
            minWidth: 320,
            minHeight: 360,
          ),
          child: PrivacyPolicyPage(
            onClose: () => Navigator.of(dialogContext).pop(),
          ),
        ),
      );
    },
  );
}

/// Tile with the app's programmatic identity: who maintains it, its package
/// name, the published version and the date the build was produced.
class _PrivacyPolicyInfoTile extends StatelessWidget {
  const _PrivacyPolicyInfoTile({required this.colors, required this.theme});

  final ColorScheme colors;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      ('Programmer', appDeveloper),
      ('Package name', appPackageName),
      ('Version', appVersion),
      ('Date updated', resolveBuildDate()),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: colors.primary),
              const SizedBox(width: 6),
              Text('App information', style: theme.textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: 8),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    child: Text(label, style: theme.textTheme.labelMedium),
                  ),
                  Expanded(
                    child: SelectableText(
                      value,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// In-app Privacy Policy view with a header and scrollable text.
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          Container(
            color: colors.surfaceContainerHighest,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Icon(Icons.privacy_tip_outlined, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Privacy Policy',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Close and return to the app',
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PrivacyPolicyInfoTile(colors: colors, theme: theme),
                  const SizedBox(height: 18),
                  for (final (heading, body) in privacyPolicySections) ...[
                    Text(heading, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(body, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 18),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
