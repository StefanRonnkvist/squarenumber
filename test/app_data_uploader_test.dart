import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squarenumber/services/app_data_uploader.dart';
import 'package:squarenumber/services/app_metadata.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'best_score': 420,
      'score_history': <String>['{"score":420}'],
      'unrelated_key': 'ignored',
    });
  });

  test('posts persisted app data as form fields to appdata.php', () async {
    late http.Request captured;
    final MockClient client = MockClient((http.Request request) async {
      captured = request;
      return http.Response('Success', 200);
    });

    final http.Response response = await uploadCurrentAppData(client: client);

    expect(response.statusCode, 200);
    expect(captured.method, 'POST');
    expect(captured.url.toString(), appDataUploadEndpoint);
    expect(
      captured.url.toString(),
      'https://stefanronnkvist.com/appdata.php',
    );
    expect(
      captured.headers['Content-Type'],
      contains('application/x-www-form-urlencoded'),
    );

    final Map<String, String> fields = Uri.splitQueryString(captured.body);
    expect(
      fields.keys.toSet(),
      containsAll(<String>{
        'developer',
        'appName',
        'packageName',
        'buildDate',
        'appData',
      }),
    );
    expect(fields['developer'], appDeveloper);
    expect(fields['appName'], appDisplayName);
    expect(fields['packageName'], appPackageName);
    expect(fields['buildDate'], matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));

    final String csv = fields['appData']!;
    final List<String> lines = const LineSplitter().convert(csv);
    expect(
      lines.first,
      'submittedAt,packageName,appVersion,buildNumber,key,value',
    );
    expect(lines, hasLength(3)); // header + best_score + score_history
    expect(csv, contains(appPackageName));
    expect(csv, contains('best_score,420'));
    expect(csv, contains('score_history'));
    expect(csv, isNot(contains('unrelated_key')));
  });

  test('builds a single empty row when no app data is stored', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final String csv = await buildCurrentAppDataCsv();

    final List<String> lines = const LineSplitter().convert(csv);
    expect(lines, hasLength(2));
    expect(lines[1], endsWith(',,'));
  });

  test('uploadCurrentAppDataCsv returns true on success and posts CSV', () async {
    late http.Request captured;
    final MockClient client = MockClient((http.Request request) async {
      captured = request;
      return http.Response('OK', 200);
    });
    expect(await uploadCurrentAppDataCsv(client: client), isTrue);
    expect(captured.method, 'POST');
    expect(captured.url.toString(), appDataUploadEndpoint);
    final Map<String, String> fields = Uri.splitQueryString(captured.body);
    expect(fields['appData'], contains('best_score,420'));
  });

  test('uploadCurrentAppDataCsv returns false on server error', () async {
    final MockClient failing = MockClient(
      (_) async => http.Response('nope', 500),
    );
    expect(await uploadCurrentAppDataCsv(client: failing), isFalse);
  });

  test('uploadCurrentAppDataCsv returns false on thrown exception', () async {
    final MockClient throwing = MockClient(
      (_) async => throw const SocketException('offline'),
    );
    expect(await uploadCurrentAppDataCsv(client: throwing), isFalse);
  });
}
