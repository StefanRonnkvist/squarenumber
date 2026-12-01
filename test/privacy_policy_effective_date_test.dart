import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:squarenumber/app/app_metadata.dart';
import 'package:squarenumber/features/legal/widgets/privacy_policy_tab.dart';

void main() {
  testWidgets('privacy policy effective date follows the supplied build date', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: PrivacyPolicyTab(effectiveDate: '12/01/2026')),
    );

    expect(find.textContaining('Effective Date: 12/01/2026'), findsOneWidget);
    expect(find.textContaining('04/23/2026'), findsNothing);
  });

  testWidgets('privacy policy effective date is resolved at runtime', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PrivacyPolicyTab()));

    expect(
      find.textContaining('Effective Date: ${resolveBuildDate()}'),
      findsOneWidget,
    );
  });

  test('resolveBuildDate formats and pads to MM/dd/yyyy', () {
    expect(resolveBuildDate(), matches(RegExp(r'^\d{2}/\d{2}/\d{4}$')));
    expect(formatBuildDate(DateTime(2026, 1, 2)), '01/02/2026');
    expect(formatBuildDate(DateTime(2026, 12, 31)), '12/31/2026');
  });
}
