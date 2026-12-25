import 'package:material_ui/material_ui.dart';
import 'package:squarenumber/services/app_data_uploader.dart';
import 'package:squarenumber/settings/contact_page.dart';
import 'package:squarenumber/settings/submissions_csv_page.dart';
import 'package:squarenumber/settings/score_history_entry.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({
    super.key,
    required this.speedMultiplier,
    required this.currentScore,
    required this.minNumber,
    required this.maxNumber,
    required this.squareSize,
    required this.themeMode,
    required this.scoreHistory,
    required this.onClearScoreHistory,
    this.maxContentWidth = 420,
    required this.onSpeedChanged,
    required this.onMinNumberChanged,
    required this.onMaxNumberChanged,
    required this.onSquareSizeChanged,
    required this.onThemeModeChanged,
  });

  final double speedMultiplier;
  final int currentScore;
  final int minNumber;
  final int maxNumber;
  final double? squareSize;
  final ThemeMode themeMode;
  final List<ScoreHistoryEntryData> scoreHistory;
  final VoidCallback onClearScoreHistory;
  final double maxContentWidth;
  final ValueChanged<double> onSpeedChanged;
  final ValueChanged<int> onMinNumberChanged;
  final ValueChanged<int> onMaxNumberChanged;
  final ValueChanged<double> onSquareSizeChanged;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  static final Uri _supportContactUri = Uri.parse(
    'https://stefanronnkvist.com/contact.php',
  );

  late final TextEditingController _minNumberController;
  late final TextEditingController _maxNumberController;
  late final FocusNode _minNumberFocusNode;
  late final FocusNode _maxNumberFocusNode;
  bool _isUploadingAppData = false;

  @override
  void initState() {
    super.initState();
    _minNumberController = TextEditingController(text: _formattedMinNumber);
    _maxNumberController = TextEditingController(text: _formattedMaxNumber);
    _minNumberFocusNode = FocusNode();
    _maxNumberFocusNode = FocusNode();
  }

  Future<void> _onUploadAppDataPressed() async {
    if (_isUploadingAppData) {
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Upload App Data'),
          content: const Text(
            'Share your saved best score, score history, and paused game '
            'snapshot with the developer for troubleshooting?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Upload'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() {
      _isUploadingAppData = true;
    });

    final bool success = await uploadCurrentAppDataCsv();

    if (!mounted) {
      return;
    }

    setState(() {
      _isUploadingAppData = false;
    });

    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'App data uploaded.'
              : 'Unable to upload app data. Check your connection and try again.',
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(covariant SettingsTab oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Reflect parent-side range corrections only when doing so will not
    // overwrite text that the user is actively editing.
    final nextMinNumber = _formattedMinNumber;
    if (!_minNumberFocusNode.hasFocus &&
        _minNumberController.text != nextMinNumber) {
      _minNumberController.text = nextMinNumber;
    }

    final nextMaxNumber = _formattedMaxNumber;
    if (!_maxNumberFocusNode.hasFocus &&
        _maxNumberController.text != nextMaxNumber) {
      _maxNumberController.text = nextMaxNumber;
    }
  }

  String get _formattedMinNumber => '${widget.minNumber}';
  String get _formattedMaxNumber => '${widget.maxNumber}';

  @override
  void dispose() {
    _minNumberController.dispose();
    _maxNumberController.dispose();
    _minNumberFocusNode.dispose();
    _maxNumberFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.maxContentWidth),
        child: DefaultTabController(
          length: 4,
          initialIndex: widget.currentScore == 0 ? 3 : 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'Controls'),
                  Tab(text: 'Score History'),
                  Tab(text: 'Information'),
                  Tab(text: 'Help'),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildControlsTab(context),
                    _buildHistoryTab(),
                    _buildInformationTab(context),
                    _buildHelpTab(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlsTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Movement Speed',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Slider(
            value: widget.speedMultiplier,
            min: 0.2,
            max: 1.5,
            divisions: 13,
            label: '${widget.speedMultiplier.toStringAsFixed(2)}x',
            onChanged: widget.onSpeedChanged,
          ),
          const SizedBox(height: 8),
          Text(
            'Current speed: ${widget.speedMultiplier.toStringAsFixed(2)}x',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          const Text(
            'Lower values make the squares fall more slowly.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _minNumberController,
            focusNode: _minNumberFocusNode,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Lowest Number',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              final parsed = int.tryParse(value);
              if (parsed != null) {
                widget.onMinNumberChanged(parsed);
              }
            },
            onFieldSubmitted: (value) {
              final parsed = int.tryParse(value);
              if (parsed != null) {
                widget.onMinNumberChanged(parsed);
              }
              setState(() {});
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _maxNumberController,
            focusNode: _maxNumberFocusNode,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Highest Number',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              final parsed = int.tryParse(value);
              if (parsed != null) {
                widget.onMaxNumberChanged(parsed);
              }
            },
            onFieldSubmitted: (value) {
              final parsed = int.tryParse(value);
              if (parsed != null) {
                widget.onMaxNumberChanged(parsed);
              }
              setState(() {});
            },
          ),
          const SizedBox(height: 16),
          Text('Theme Mode', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment<ThemeMode>(
                value: ThemeMode.system,
                label: Text('System'),
                icon: Icon(Icons.brightness_auto),
              ),
              ButtonSegment<ThemeMode>(
                value: ThemeMode.light,
                label: Text('Light'),
                icon: Icon(Icons.light_mode),
              ),
              ButtonSegment<ThemeMode>(
                value: ThemeMode.dark,
                label: Text('Dark'),
                icon: Icon(Icons.dark_mode),
              ),
            ],
            selected: {widget.themeMode},
            onSelectionChanged: (selection) {
              if (selection.isNotEmpty) {
                widget.onThemeModeChanged(selection.first);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    final entries = widget.scoreHistory;
    if (entries.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No leaderboard entries yet. Start a run to place a score in the top 10.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 420;
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      'Top scores: ${entries.length}/10',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  if (compact)
                    IconButton(
                      onPressed: widget.onClearScoreHistory,
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Clear History',
                    )
                  else
                    TextButton.icon(
                      onPressed: widget.onClearScoreHistory,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Clear History'),
                    ),
                ],
              );
            },
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = entries[index];
              final rank = index + 1;
              final colorScheme = Theme.of(context).colorScheme;
              return Card(
                color: item.isCurrent ? colorScheme.secondaryContainer : null,
                child: ListTile(
                  leading: CircleAvatar(child: Text('$rank')),
                  title: Text('Score: ${item.score}'),
                  subtitle: Text(
                    'Game speed: ${item.speedMultiplier.toStringAsFixed(2)}x • ${item.layout}',
                  ),
                  trailing: item.isCurrent
                      ? const Chip(label: Text('Current'))
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInformationTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Information',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Send feedback, bug reports, or gameplay questions directly from this tab.',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ContactPage(
            serverUri: _supportContactUri,
            showAppBar: false,
            wrapInScaffold: false,
          ),
          const SizedBox(height: 24),
          Text(
            'Hosted Submissions',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Recent content returned by the host for this app is shown below.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 320,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: const SubmissionsCsvCardsView(),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'App Data Upload',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Optionally upload your saved best score, score history, and '
            'paused game snapshot so the developer can help troubleshoot. The '
            'upload is posted to appdata.php and appears in the public, '
            'read-only listing at appdata.csv.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Center(
            child: FilledButton.icon(
              onPressed: _isUploadingAppData ? null : _onUploadAppDataPressed,
              icon: _isUploadingAppData
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_outlined),
              label: Text(
                _isUploadingAppData ? 'Uploading...' : 'Upload App Data',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpTab(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'How to Play',
            style: textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Guide each falling square into a match on the five-column board, trigger cascades, and keep the stack below the top border.',
            style: textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.touch_app_outlined),
                    title: Text('Move the active square'),
                    subtitle: Text(
                      'Select Start, then drag the falling square sideways or down. Releasing it snaps it to one of five columns; it keeps falling until it lands. Only landed squares are locked in place. On a narrow screen, Start/Pause and New Game may appear as icon buttons with tooltips.',
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.grid_on_outlined),
                    title: Text('Make a clear'),
                    subtitle: Text(
                      'Clear 2+ equal squares that touch at an edge or corner. You can also clear 3+ unique consecutive values connected vertically or horizontally. Such a chain may turn corners, but a repeated value such as 1-2-1 is not a valid chain.',
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.calculate_outlined),
                    title: Text('Score and build cascades'),
                    subtitle: Text(
                      'For each clear, add (the sum of values x the size) for every matching group, then multiply by the cascade multiplier. It starts at x1, increases after each clear in the cascade, and resets when the next square appears. A floating indicator shows the points earned.',
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.speed_outlined),
                    title: Text('Survive the rising pace'),
                    subtitle: Text(
                      'Your chosen base speed is increased by 0.10x for every 501 points, up to 1.50x total. Raising the base speed or earning a score-based speed increase flashes a cartoon “Speed Up” message; every 1,000 points also triggers a +1000 celebration. When both occur together, the Speed Up message waits and appears right after the +1000 celebration ends, so the two never overlap or block each other on screen. The run ends when a placed square extends above the top border.',
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.save_outlined),
                    title: Text('Pause, restore, and restart'),
                    subtitle: Text(
                      'Start/Pause toggles the current run. New Game clears the board, records a positive score, and starts a fresh run immediately. Game over completes the run and changes the control to Restart. Leaving the app or switching away from the game on a phone pauses it; a non-empty board is saved and restored paused the next time you open the app.',
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.leaderboard_outlined),
                    title: Text('Track your scores'),
                    subtitle: Text(
                      'Score History keeps your 10 highest completed runs on this device, sorted by score. A positive current score appears as Current only when it qualifies for the top 10. Clear History removes saved runs and resets your highest score to your current game score.',
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.tune_outlined),
                    title: Text('Tune the game'),
                    subtitle: Text(
                      'Controls lets you choose base speed (0.20x–1.50x), the lowest and highest generated numbers, and system, light, or dark theme. Changing either number bound starts a fresh board; speed and theme apply directly. When there is no run in progress, Settings opens on the Help tab.',
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.devices_outlined),
                    title: Text('Play anywhere'),
                    subtitle: Text(
                      'The adaptive layout supports phones, tablets, and desktop screens, with a five-column board whose squares scale to the play area. Phone gameplay uses portrait orientation; rotating a running board pauses the game. Score History labels runs Phone, Tablet, or Desktop.',
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.privacy_tip_outlined),
                    title: Text('Privacy Policy'),
                    subtitle: Text(
                      'Tap the shield icon in the top bar to open the Privacy Policy dialog. It shows the policy text in-app (no network request) together with the programmer, package name, version, and date updated. Close the dialog to return to the app.',
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.support_agent_outlined),
                    title: Text('Get help and send feedback'),
                    subtitle: Text(
                      'Open Information for the feedback form and hosted-submission viewer. Sending feedback or loading hosted submissions requires an internet connection. Once per launch, the app posts only its app name, package name, developer name, and build date to the developer website. The Information tab also has an opt-in Upload App Data button that sends your saved best score, score history, and paused game snapshot as CSV, along with the app identity fields, only when you confirm; the upload goes to appdata.php and is listed publicly at appdata.csv. Your board, best score, and score history are stored on this device; no account is required.',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
