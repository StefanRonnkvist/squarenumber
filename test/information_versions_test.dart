import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:squarenumber/services/app_metadata.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('information tab shows AAB and MSIX versions', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: buildSettingsTab(currentScore: 1))),
    );

    DefaultTabController.of(
      tester.element(find.byType(TabBarView)),
    ).animateTo(2);
    await tester.pump();
    await tester.pump(kTabScrollDuration);

    expect(find.text('AAB version'), findsOneWidget);
    expect(find.text(appAabVersion), findsOneWidget);
    expect(find.text('MSIX version'), findsOneWidget);
    expect(find.text(appMsixVersion), findsOneWidget);
  });
}
