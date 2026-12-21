import 'package:http/http.dart' as http;
import 'package:squarenumber/services/app_metadata.dart';

/// Endpoint that receives this app's build metadata.
const String appDataEndpoint = 'https://stefanronnkvist.com/appdata.php';

/// Posts the app identity at startup.
///
/// The endpoint deduplicates `appdata.csv` by package name and keeps only the
/// most recent `buildDate`, so it reads `developer`, `appName`, `packageName`
/// and `buildDate` (camelCase, matching the field names on the server).
///
/// Reporting is best-effort: network errors, timeouts, and non-success HTTP
/// responses return `false` and never prevent the app from starting.
Future<bool> postAppData({http.Client? client}) async {
  final Map<String, String> payload = <String, String>{
    'developer': appDeveloper,
    'appName': appDisplayName,
    'packageName': resolveFullPackageName(appPackageName),
    'buildDate': resolveBuildDate(),
  };

  final bool ownsClient = client == null;
  final http.Client httpClient = client ?? http.Client();
  try {
    final http.Response response = await httpClient
        .post(Uri.parse(appDataEndpoint), body: payload)
        .timeout(const Duration(seconds: 10));
    return response.statusCode >= 200 && response.statusCode < 300;
  } catch (_) {
    return false;
  } finally {
    if (ownsClient) {
      httpClient.close();
    }
  }
}
