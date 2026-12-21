import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squarenumber/services/app_metadata.dart';

/// Endpoint that receives this app's app-data upload.
///
/// The host's `appdata.php` accepts a form-urlencoded POST containing the
/// camelCase identity fields (`developer`, `appName`, `packageName`,
/// `buildDate`) and returns plain text on success.
const String appDataUploadEndpoint =
    'https://stefanronnkvist.com/appdata.php';

/// Preference keys uploaded by [buildCurrentAppDataCsv].
const List<String> appDataPreferenceKeys = <String>[
  'best_score',
  'score_history',
  'paused_game_snapshot_v1',
];

/// Builds the CSV representation of the app's persisted gameplay data.
///
/// The CSV has one row per persisted preference key (or a single empty row
/// when nothing has been stored yet) with the header:
/// `submittedAt,packageName,appVersion,buildNumber,key,value`.
Future<String> buildCurrentAppDataCsv({
  SharedPreferences? preferences,
  DateTime? submittedAt,
}) async {
  final SharedPreferences prefs =
      preferences ?? await SharedPreferences.getInstance();
  final List<String> keys =
      appDataPreferenceKeys.where(prefs.containsKey).toList(growable: false)
        ..sort();

  final StringBuffer csv = StringBuffer()
    ..writeln('submittedAt,packageName,appVersion,buildNumber,key,value');
  final String submittedAtIso = (submittedAt ?? DateTime.now())
      .toUtc()
      .toIso8601String();

  if (keys.isEmpty) {
    csv.writeln(
      '${_csvField(submittedAtIso)},${_csvField(appPackageName)},'
      '${_csvField(appVersion)},${_csvField(appBuildNumber)},,',
    );
  } else {
    for (final String key in keys) {
      csv.writeln(
        '${_csvField(submittedAtIso)},${_csvField(appPackageName)},'
        '${_csvField(appVersion)},${_csvField(appBuildNumber)},'
        '${_csvField(key)},${_csvField(_preferenceValue(prefs.get(key)))}',
      );
    }
  }

  return csv.toString();
}

/// Builds the form-urlencoded request body for the `appdata.php` endpoint.
///
/// The four camelCase identity fields are required by the server; `appData`
/// carries the persisted gameplay CSV.
Map<String, String> buildAppDataUploadFields(String csv) {
  return <String, String>{
    'developer': appDeveloper,
    'appName': appDisplayName,
    'packageName': resolveFullPackageName(appPackageName),
    'buildDate': resolveBuildDate(),
    'appData': csv,
  };
}

/// Uploads the app's persisted gameplay data through `appdata.php`.
///
/// This function only sends the Square Number preferences used for persisted
/// runs: best score, score history, and the paused-game snapshot. It does not
/// upload arbitrary preferences owned by Flutter plugins. Call it explicitly
/// (for example, after obtaining the user's consent).
///
/// Returns the server response on success. Throws [http.ClientException] when
/// the server returns a non-2xx status, and lets network errors propagate.
Future<http.Response> uploadCurrentAppData({http.Client? client}) async {
  final bool ownsClient = client == null;
  final http.Client requestClient = client ?? http.Client();
  try {
    final String csv = await buildCurrentAppDataCsv();
    final Uri endpoint = Uri.parse(appDataUploadEndpoint);
    final Map<String, String> fields = buildAppDataUploadFields(csv);

    final http.Response response = await requestClient
        .post(
          endpoint,
          headers: const <String, String>{
            'Content-Type':
                'application/x-www-form-urlencoded; charset=UTF-8',
            'Accept': 'text/plain, application/json, */*',
          },
          body: fields,
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        'App data upload failed with status ${response.statusCode}.',
        endpoint,
      );
    }
    return response;
  } finally {
    if (ownsClient) {
      requestClient.close();
    }
  }
}

/// Best-effort variant of [uploadCurrentAppData] that never throws.
///
/// Returns `true` when the upload succeeds and `false` for any network error,
/// timeout, or non-2xx server response. Intended for UI callers that only need
/// a success/failure signal.
Future<bool> tryUploadCurrentAppData({http.Client? client}) async {
  try {
    await uploadCurrentAppData(client: client);
    return true;
  } catch (_) {
    return false;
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
