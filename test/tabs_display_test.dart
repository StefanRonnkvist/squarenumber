import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squarenumber/app/main_app.dart';
import 'package:squarenumber/features/game/widgets/falling_squares_area.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpApp(WidgetTester tester, Size size) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MainApp());
    await tester.pump();
  }

  testWidgets('phone shows Game, Settings and Privacy tabs', (tester) async {
    await pumpApp(tester, const Size(400, 800));

    expect(find.text('Game'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Privacy'), findsOneWidget);

    await tester.tap(find.text('Privacy'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Privacy Policy and Warranty'), findsOneWidget);
    // Game board must not be mounted while another tab owns the viewport.
    expect(tester.takeException(), isNull);
  });

  testWidgets('tablet side panel offers Settings and Privacy', (tester) async {
    await pumpApp(tester, const Size(900, 800));

    expect(find.byType(FallingSquaresArea), findsOneWidget);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Privacy'), findsOneWidget);

    await tester.tap(find.text('Privacy'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Information Collection'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop side panel offers Settings and Privacy', (tester) async {
    await pumpApp(tester, const Size(1440, 900));

    expect(find.byType(FallingSquaresArea), findsOneWidget);
    expect(find.text('Privacy'), findsOneWidget);

    await tester.tap(find.text('Privacy'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Information Collection'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('embedded privacy tab does not duplicate its title',
      (tester) async {
    await pumpApp(tester, const Size(1440, 900));

    await tester.tap(find.text('Privacy'));
    await tester.pumpAndSettle();

    // The panel header now names the section, so "Privacy Policy" appears once
    // as the header (the body heading is suppressed when embedded).
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.textContaining('Privacy Policy and Warranty'), findsNothing);
    // Only the TabBar's own "Settings" tab label remains.
    expect(find.text('Settings'), findsOneWidget);
    expect(find.textContaining('Information Collection'), findsOneWidget);
  });
}
