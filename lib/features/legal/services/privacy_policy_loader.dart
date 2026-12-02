import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squarenumber/app/app_metadata.dart';
import 'package:squarenumber/features/legal/data/bundled_privacy_policy.dart';
import 'package:squarenumber/features/legal/models/privacy_policy_document.dart';

/// Reads the privacy policy from https://privacy.stefanronnkvist.com/ so the
/// Privacy tab can show the published text and layout instead of a copy that
/// has to be edited by hand.
///
/// The site is a Flutter web app, so the policy copy is not in the HTML: it is
/// compiled into `main.dart.js` as title/body entries. [parsePublishedScript]
/// extracts them in document order; [load] fetches them once during boot and
/// falls back to the bundled copy when the site cannot be reached.
class PrivacyPolicyLoader extends ChangeNotifier {
  PrivacyPolicyLoader({
    this.timeout = const Duration(seconds: 5),
    this._client,
  });

  /// Upper bound on the startup fetch so a slow network can never hold the
  /// splash screen past its own timer.
  final Duration timeout;

  /// Injected transport for tests; null means "create and close one per
  /// fetch", so the loader never leaks an unowned client.
  final http.Client? _client;

  SharedPreferences? _preferences;

  PrivacyPolicyDocument _document = bundledPrivacyPolicy;
  bool _isLoading = false;
  bool _wasFetched = false;

  /// Bundled copy for backward compatibility with the pre-fetch screens.
  static final PrivacyPolicyDocument bundled = bundledPrivacyPolicy;

  /// Currently displayed policy: the bundled copy until [load] succeeds.
  PrivacyPolicyDocument get document => _document;

  bool get isLoading => _isLoading;

  /// True once a fetch attempt has finished, either with the live copy or a
  /// fallback. Used to show a short "offline" hint instead of pretending the
  /// bundled copy came from the site.
  bool get wasFetched => _wasFetched;

  /// One-shot process that runs during boot: restores the last good copy from
  /// disk, fetches the published page, and publishes whichever is available.
  /// Never throws; network problems simply keep the bundled copy.
  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    final cached = await _readCached();
    if (cached != null) {
      _document = cached;
      notifyListeners();
    }

    final fetched = await _fetchPublished();
    if (fetched != null) {
      _document = fetched;
      unawaited(_writeCache(fetched));
    }

    _isLoading = false;
    _wasFetched = true;
    notifyListeners();
  }

  Future<PrivacyPolicyDocument?> _fetchPublished() async {
    final client = _client ?? http.Client();
    try {
      final response = await client
          .get(
            Uri.parse(PrivacyPolicyDocument.compiledScriptUrl),
            headers: const {
              'Accept': 'text/javascript, application/javascript',
            },
          )
          .timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }
      final document = parsePublishedScript(response.body);
      return document?.copyWith(source: PrivacyPolicySource.online);
    } catch (error) {
      // Offline, DNS failure, timeout, or an unexpected payload: keep whatever
      // copy is already showing.
      debugPrint('Privacy policy fetch failed: $error');
      return null;
    } finally {
      if (_client == null) {
        client.close();
      }
    }
  }

  Future<PrivacyPolicyDocument?> _readCached() async {
    try {
      final preferences = _preferences ??=
          await SharedPreferences.getInstance();
      final raw = preferences.getString(_cacheKey);
      if (raw == null || raw.isEmpty) {
        return null;
      }
      return PrivacyPolicyDocument.fromJson(jsonDecode(raw));
    } catch (error) {
      debugPrint('Privacy policy cache read failed: $error');
      return null;
    }
  }

  Future<void> _writeCache(PrivacyPolicyDocument document) async {
    try {
      final preferences = _preferences ??=
          await SharedPreferences.getInstance();
      await preferences.setString(_cacheKey, jsonEncode(document.toJson()));
    } catch (error) {
      debugPrint('Privacy policy cache write failed: $error');
    }
  }

  static const String _cacheKey = 'privacy_policy_published_copy';

  static final RegExp _visualHeading = RegExp(
    r'"(Privacy Policy and Warranty for [^"]+)"',
  );
  static final RegExp _effectiveDate = RegExp(
    r'"Effective Date: (\d{2}/\d{2}/\d{4})"',
  );
  // The site builds its date at runtime instead of shipping a literal (its
  // helper joins month/day/year with slashes), so mirror it with the build
  // date whenever the rendered label is present but carries no literal date.
  static final RegExp _runtimeEffectiveDate = RegExp(
    r'"Effective Date: "\s*\+',
  );
  static final RegExp _monthDayYearOrder = RegExp(
    r'2,"0"\)\+"/"\+',
  );
  static final RegExp _sectionEntry = RegExp(
    r'new A\.d0\(("(?:[^"\\]|\\.)*"),\s*("(?:[^"\\]|\\.)*")\)',
  );
  // Flutter splits nearby literals with `<...>` escapes (e.g. "1 <4>x<4> total");
  // undo those so the text renders exactly as the page shows it.
  static final RegExp _formatEscape = RegExp(r'<\d+>');

  /// Extracts the policy from the compiled Flutter web script. Returns null
  /// when the payload does not look like the published policy, so a build
  /// change on the site cannot silently blank the tab.
  @visibleForTesting
  static PrivacyPolicyDocument? parsePublishedScript(String script) {
    final sections = <PrivacyPolicySection>[];
    for (final match in _sectionEntry.allMatches(script)) {
      final title = _decodeLiteral(match.group(1));
      final body = _decodeLiteral(match.group(2));
      if (title == null || body == null || title.isEmpty) {
        continue;
      }
      sections.add(PrivacyPolicySection(title, body));
    }

    if (sections.isEmpty) {
      return null;
    }

    final headingMatch = _visualHeading.firstMatch(script);
    final title = _decodeLiteral(headingMatch?.group(1));

    // Prefer a literal date. The published site instead renders
    // "Effective Date: " + a runtime-computed value, so mirror that with the
    // build date; an empty capture (the site's own prefix) counts as absent.
    String? effectiveDate;
    final dateMatch = _effectiveDate.firstMatch(script);
    if (dateMatch != null) {
      final literal = dateMatch.group(1)?.trim();
      if (literal != null && literal.isNotEmpty) {
        effectiveDate = literal;
      }
    }
    if (effectiveDate == null &&
        _runtimeEffectiveDate.hasMatch(script) &&
        _monthDayYearOrder.hasMatch(script)) {
      effectiveDate = formatBuildDate(DateTime.now());
    }

    return PrivacyPolicyDocument(
      title: (title == null || title.isEmpty)
          ? bundledPrivacyPolicy.title
          : title,
      effectiveDate: effectiveDate,
      sections: List.unmodifiable(sections),
      source: PrivacyPolicySource.online,
    );
  }

  static String? _decodeLiteral(String? literal) {
    if (literal == null) {
      return null;
    }
    // Values arrive either bare (regex capture without quotes) or as a full
    // double-quoted literal, so normalize to the quoted inner text.
    var inner = literal.trim();
    if (inner.length >= 2 && inner.startsWith('"') && inner.endsWith('"')) {
      inner = inner.substring(1, inner.length - 1);
    }
    try {
      final decoded = jsonDecode('"$inner"');
      return decoded is String
          ? decoded.replaceAll(_formatEscape, '').trim()
          : null;
    } on FormatException {
      return inner.replaceAll(_formatEscape, '').trim();
    }
  }
}
