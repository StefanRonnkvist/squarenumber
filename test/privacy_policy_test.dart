import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:squarenumber/services/app_metadata.dart';
import 'package:squarenumber/game/falling_squares_area.dart';
import 'package:squarenumber/settings/privacy_policy_tab.dart';

import 'test_helpers.dart';

void main() {
  test('policy text carries all sections', () {
    expect(
      privacyPolicySections.map((section) => section.$1).toList(),
      containsAll(<String>[
        'Information Collection',
        'Data Storage',
        'Third-Party Services',
        'Warranty Disclaimer',
        'Policy Changes',
      ]),
    );
  });

  testWidgets('dialog shows the policy text and the metadata tile', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: PrivacyPolicyPage(onClose: _noop)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('App information'), findsOneWidget);
    expect(find.text('Information Collection'), findsOneWidget);
    expect(find.text('Programmer'), findsOneWidget);
    expect(find.text(appDeveloper), findsOneWidget);
    expect(find.text('Package name'), findsOneWidget);
    expect(find.text(appPackageName), findsOneWidget);
    expect(find.text('Version'), findsOneWidget);
    expect(find.text(appVersion), findsOneWidget);
    expect(find.text('Date updated'), findsOneWidget);
    expect(find.text(resolveBuildDate()), findsOneWidget);
  });

  testWidgets('Privacy Policy button opens the dialog without changing tab', (
    tester,
  ) async {
    await pumpMainApp(tester, size: const Size(1440, 900));

    // Desktop layout shows the game board side by side with the side panel.
    expect(find.byType(FallingSquaresArea), findsOneWidget);

    await tester.tap(find.byTooltip('Privacy Policy'));
    await tester.pumpAndSettle();

    expect(find.text('Information Collection'), findsOneWidget);
    expect(find.text(appDeveloper), findsOneWidget);
    expect(find.text(appPackageName), findsOneWidget);
    expect(find.text(appVersion), findsOneWidget);
    expect(find.text(resolveBuildDate()), findsOneWidget);

    // The game board is still underneath the dialog; no tab changed.
    expect(find.byType(FallingSquaresArea), findsOneWidget);

    await tester.tap(find.byTooltip('Close and return to the app'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Close and return to the app'), findsNothing);
    expect(find.byType(FallingSquaresArea), findsOneWidget);
  });

  testWidgets('phone app bar button opens the dialog', (tester) async {
    await pumpMainApp(tester, size: const Size(400, 800));

    await tester.tap(find.byTooltip('Privacy Policy'));
    await tester.pumpAndSettle();

    expect(find.text('Information Collection'), findsOneWidget);
    expect(find.text(appPackageName), findsOneWidget);
  });
}

void _noop() {}
