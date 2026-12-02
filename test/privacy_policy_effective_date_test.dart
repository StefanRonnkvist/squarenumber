import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:squarenumber/app/app_metadata.dart';
import 'package:squarenumber/features/legal/data/bundled_privacy_policy.dart';
import 'package:squarenumber/features/legal/models/privacy_policy_document.dart';
import 'package:squarenumber/features/legal/services/privacy_policy_loader.dart';
import 'package:squarenumber/features/legal/widgets/privacy_policy_tab.dart';

void main() {
  testWidgets('privacy policy effective date follows the supplied date', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: PrivacyPolicyTab(effectiveDate: '12/01/2026')),
    );

    expect(find.text('Effective Date: 12/01/2026'), findsOneWidget);
  });

  testWidgets('privacy policy falls back to the build date', (tester) async {
    // The published site computes its effective date at runtime, so the
    // bundled copy carries none and the tab shows the running build's date.
    expect(bundledPrivacyPolicy.effectiveDate, isNull);

    await tester.pumpWidget(const MaterialApp(home: PrivacyPolicyTab()));

    expect(find.text('Effective Date: ${resolveBuildDate()}'), findsOneWidget);
  });

  testWidgets('privacy policy renders every published section in order', (
    tester,
  ) async {
    // Tall surface so the whole policy is laid out without scrolling.
    await tester.binding.setSurfaceSize(const Size(800, 4000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(home: PrivacyPolicyTab(document: bundledPrivacyPolicy)),
    );

    expect(find.textContaining('Privacy Policy and Warranty'), findsOneWidget);
    expect(find.text('Information Collection'), findsOneWidget);
    expect(find.text('Data Storage'), findsOneWidget);
    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('Square Number'), findsWidgets);
    expect(
      find.textContaining('com.stefanronnkvist.squarenumber'),
      findsOneWidget,
    );
    expect(find.textContaining('Showing bundled copy'), findsOneWidget);

    // The 17 published sections appear in the published order.
    final titles = [
      for (final section in bundledPrivacyPolicy.sections) section.title,
    ];
    expect(titles, hasLength(17));
    expect(titles.first, 'Information Collection');
    expect(
      titles.indexOf('Projects'),
      lessThan(titles.indexOf('Square Number')),
    );
    expect(titles.take(17).last, 'Policy Changes');
  });

  group('parsePublishedScript', () {
    const script = '''
      o=A.d([A.k8("Privacy Policy and Warranty for StefanRonnkvist.com",o==null?r:o.a5b("Georgia",B.dq,1.2)),B.jW,A.k8("Effective Date: "+A.ay3(),B.Ny),B.wO],n)
      ay3(){var s,r=\$.anJ()
      if(r.b.test(""))return""
      s=new A.fF(Date.now(),0,!1)
      return B.e.kc(B.j.k(A.aij(s)),2,"0")+"/"+B.e.kc(B.j.k(A.aii(s)),2,"0")+"/"+A.aik(s)}
      B.Ip=new A.d0("Information Collection","This website may collect information that you provide directly.")
      B.In=new A.d0("Data Storage","All storage is local to your device.")
      B.Ir=new A.d0("Square Number","Package: com.stefanronnkvist.squarenumber")
    ''';

    test('extracts title, runtime date, and sections in document order', () {
      final document = PrivacyPolicyLoader.parsePublishedScript(script);

      expect(document, isNotNull);
      expect(
        document!.title,
        'Privacy Policy and Warranty for StefanRonnkvist.com',
      );
      expect(document.isOnline, isTrue);
      // The site builds the date at runtime; we mirror it with today's date.
      expect(document.effectiveDate, matches(RegExp(r'^\d{2}/\d{2}/\d{4}$')));
      expect(document.sections.map((section) => section.title), [
        'Information Collection',
        'Data Storage',
        'Square Number',
      ]);
      expect(document.sections[1].body, 'All storage is local to your device.');
    });

    test('keeps a literal effective date when the site ships one', () {
      const literal = r'''
        "Effective Date: 04/23/2026"
        B.Ip=new A.d0("Information Collection","Body")
      ''';
      final document = PrivacyPolicyLoader.parsePublishedScript(literal);

      expect(document!.effectiveDate, '04/23/2026');
    });

    test('returns null for a payload without policy entries', () {
      expect(PrivacyPolicyLoader.parsePublishedScript('var x = 1;'), isNull);
    });

    test('decodes escaped literals and drops text-format escapes', () {
      const escaped = r'B.Ip=new A.d0("Say \"hi\"","1 <4>x<4> total")';
      final document = PrivacyPolicyLoader.parsePublishedScript(escaped);

      expect(document!.sections.single.title, 'Say "hi"');
      expect(document.sections.single.body, '1 x total');
    });
  });

  test('document round-trips through JSON for offline caching', () {
    final restored = PrivacyPolicyDocument.fromJson(
      bundledPrivacyPolicy.toJson(),
    );

    expect(restored, isNotNull);
    expect(restored!.title, bundledPrivacyPolicy.title);
    expect(restored.effectiveDate, isNull);
    expect(restored.sections, bundledPrivacyPolicy.sections);
    expect(restored.source, PrivacyPolicySource.bundled);
  });

  test('bundled copy matches the number of apps the site covers', () {
    final appSections = bundledPrivacyPolicy.sections
        .where((section) => section.body.startsWith('Package: '))
        .map((section) => section.body.replaceFirst('Package: ', ''));

    expect(appSections, [
      'com.stefanronnkvist.grammarstudy',
      'com.stefanronnkvist.mathsimple',
      'com.stefanronnkvist.numberpick',
      'com.stefanronnkvist.airlineinvestor',
      'com.stefanronnkvist.playpoker',
      'com.stefanronnkvist.squarenumber',
      'com.stefanronnkvist.shufflemaster',
      'com.stefanronnkvist.maintenancemanager',
      'com.stefanronnkvist.imageresize',
    ]);
  });
}
