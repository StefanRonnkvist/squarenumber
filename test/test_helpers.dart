// Shared setup for widget tests. The same mock-preferences + surface-size +
// pump sequence, and the full SettingsTab constructor, were copied into
// several test files; these helpers keep a single copy.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squarenumber/app/main_app.dart';
import 'package:squarenumber/features/settings/models/score_history_entry.dart';
import 'package:squarenumber/features/settings/widgets/settings_tab.dart';

/// Resets persisted preferences before each test. Call from `setUp`.
void resetPreferences([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
}

/// Sets the test surface size and restores it when the test ends.
Future<void> useSurfaceSize(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

/// Pumps [MainApp] at an optional surface size, with empty preferences unless
/// [preferences] supplies initial values.
Future<void> pumpMainApp(
  WidgetTester tester, {
  Size? size,
  Map<String, Object> preferences = const {},
  bool settle = true,
}) async {
  SharedPreferences.setMockInitialValues(preferences);
  if (size != null) {
    await useSurfaceSize(tester, size);
  }
  await tester.pumpWidget(const MainApp());
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

/// Builds a [SettingsTab] with inert callbacks so a test can target one tab.
Widget buildSettingsTab({
  int currentScore = 0,
  double speedMultiplier = 0.6,
  int minNumber = 1,
  int maxNumber = 20,
  List<ScoreHistoryEntryData> scoreHistory = const [],
}) {
  return SettingsTab(
    speedMultiplier: speedMultiplier,
    currentScore: currentScore,
    minNumber: minNumber,
    maxNumber: maxNumber,
    squareSize: null,
    themeMode: ThemeMode.system,
    scoreHistory: scoreHistory,
    onClearScoreHistory: () {},
    onSpeedChanged: (_) {},
    onMinNumberChanged: (_) {},
    onMaxNumberChanged: (_) {},
    onSquareSizeChanged: (_) {},
    onThemeModeChanged: (_) {},
  );
}
