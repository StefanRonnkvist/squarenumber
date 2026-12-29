import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('help tab explains current gameplay and saved runs', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: buildSettingsTab())),
    );

    expect(find.text('How to Play'), findsOneWidget);
    expect(find.text('Move the active square'), findsOneWidget);
    expect(find.text('Make a clear'), findsOneWidget);
    expect(find.text('Score and build cascades'), findsOneWidget);
    expect(find.text('Survive the rising pace'), findsOneWidget);
    expect(find.textContaining('cartoon “Speed Up” message'), findsOneWidget);
    expect(find.textContaining('+1000 celebration'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('Track your scores'),
      find.byType(SingleChildScrollView),
      const Offset(0, -250),
    );

    expect(find.text('Pause, restore, and restart'), findsOneWidget);
    expect(find.text('Track your scores'), findsOneWidget);
    expect(find.textContaining('10 highest completed runs'), findsOneWidget);
    expect(find.textContaining('appears as Current'), findsOneWidget);
    expect(find.text('Tune the game'), findsOneWidget);
    expect(find.textContaining('repeated value'), findsOneWidget);
    expect(find.textContaining('floating indicator'), findsOneWidget);
    expect(find.textContaining('top tab bar'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('Play anywhere'),
      find.byType(SingleChildScrollView),
      const Offset(0, -250),
    );

    expect(find.text('Play anywhere'), findsOneWidget);
    expect(find.textContaining('animated splash screen'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.textContaining('side-panel header'), findsOneWidget);
    expect(find.text('Get help and send feedback'), findsOneWidget);
    expect(find.textContaining('server response'), findsOneWidget);
    expect(find.textContaining('Top 10!'), findsOneWidget);
    expect(find.textContaining('appdata.csv'), findsOneWidget);
  });
}
