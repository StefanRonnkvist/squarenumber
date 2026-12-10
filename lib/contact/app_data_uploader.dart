import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squarenumber/app_metadata.dart';

/// Uploads the app's persisted gameplay data as CSV to the app-data endpoint.
///
/// This function only sends the Square Number preferences used for persisted
/// runs: best score, score history, and the paused-game snapshot. It does not
/// upload arbitrary preferences owned by Flutter plugins. Call it explicitly
/// (for example, after obtaining the user's consent).
Future<http.Response> uploadCurrentAppData({http.Client? client}) async {
  final bool ownsClient = client == null;
  final http.Client requestClient = client ?? http.Client();
  try {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    const List<String> appDataKeys = <String>[
      'best_score',
      'score_history',
      'paused_game_snapshot_v1',
    ];
    final List<String> keys =
        appDataKeys.where(preferences.containsKey).toList(growable: false)
          ..sort();

    final StringBuffer csv = StringBuffer()
      ..writeln('submittedAt,packageName,appVersion,buildNumber,key,value');
    final String submittedAt = DateTime.now().toUtc().toIso8601String();

    if (keys.isEmpty) {
      csv.writeln(
        '${_csvField(submittedAt)},${_csvField(appPackageName)},'
        '${_csvField(appVersion)},${_csvField(appBuildNumber)},,',
      );
    } else {
      for (final String key in keys) {
        csv.writeln(
          '${_csvField(submittedAt)},${_csvField(appPackageName)},'
          '${_csvField(appVersion)},${_csvField(appBuildNumber)},'
          '${_csvField(key)},${_csvField(_preferenceValue(preferences.get(key)))}',
        );
      }
    }

    final http.Response response = await requestClient
        .post(
          Uri.parse('https://stefanronnkvisdt.com/appdata.csv'),
          headers: const <String, String>{
            'Content-Type': 'text/csv; charset=utf-8',
            'Accept': 'text/plain, application/json, */*',
          },
          body: utf8.encode(csv.toString()),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        'App data upload failed with status ${response.statusCode}.',
        Uri.parse('https://stefanronnkvisdt.com/appdata.csv'),
      );
    }
    return response;
  } finally {
    if (ownsClient) {
      requestClient.close();
    }
  }
}

String _preferenceValue(Object? value) {
  if (value == null) {
    return '';
  }
  if (value is List<String>) {
    return jsonEncode(value);
  }
  return value.toString();
}

String _csvField(String value) {
  if (!value.contains(',') &&
      !value.contains('"') &&
      !value.contains('\r') &&
      !value.contains('\n')) {
    return value;
  }
  final String escaped = value.replaceAll('"', '""');
  return '"$escaped"';
}
