// Privacy policy document model shared by the bundled copy, the live fetch,
// and the widget that renders the policy.

/// A single titled section of the privacy policy, mirroring one entry in the
/// published policy at https://privacy.stefanronnkvist.com/.
class PrivacyPolicySection {
  const PrivacyPolicySection(this.title, this.body);

  final String title;
  final String body;

  Map<String, Object?> toJson() => {'title': title, 'body': body};

  static PrivacyPolicySection? fromJson(Object? json) {
    if (json is! Map) {
      return null;
    }
    final Object? title = json['title'];
    final Object? body = json['body'];
    if (title is! String || body is! String) {
      return null;
    }
    return PrivacyPolicySection(title, body);
  }

  @override
  bool operator ==(Object other) =>
      other is PrivacyPolicySection &&
      other.title == title &&
      other.body == body;

  @override
  int get hashCode => Object.hash(title, body);
}

/// Where the displayed policy content came from.
enum PrivacyPolicySource {
  /// The policy published at [PrivacyPolicyDocument.sourceUrl].
  online,

  /// The copy bundled with the app, used when the network is unavailable.
  bundled,
}

/// The complete privacy policy: title, effective date, and ordered sections.
class PrivacyPolicyDocument {
  const PrivacyPolicyDocument({
    required this.title,
    required this.sections,
    this.effectiveDate,
    this.source = PrivacyPolicySource.bundled,
  });

  /// Public site the policy is published from.
  static const String sourceUrl = 'https://privacy.stefanronnkvist.com/';

  /// Page the web build serves its compiled content from. The site is a Flutter
  /// web app that paints text into a canvas, so the policy copy is not in the
  /// document HTML; it lives in the `d0(title, body)` entries of `main.dart.js`.
  static const String compiledScriptUrl = '${sourceUrl}main.dart.js';

  final String title;

  /// `MM/dd/yyyy` date shown under the title. The published site computes it
  /// as the date the page was built, so it is absent from the bundled copy and
  /// supplied by the loader once the site is reached.
  final String? effectiveDate;

  /// Effective date to display: the published date when known, otherwise
  /// [fallbackDate] (the running build's date).
  String effectiveDateOr(String fallbackDate) {
    final published = effectiveDate?.trim();
    return (published == null || published.isEmpty) ? fallbackDate : published;
  }

  final List<PrivacyPolicySection> sections;

  final PrivacyPolicySource source;

  bool get isOnline => source == PrivacyPolicySource.online;

  String get sourceLabel =>
      source == PrivacyPolicySource.online ? sourceUrl : 'bundled copy';

  PrivacyPolicyDocument copyWith({
    String? title,
    String? effectiveDate,
    List<PrivacyPolicySection>? sections,
    PrivacyPolicySource? source,
  }) {
    return PrivacyPolicyDocument(
      title: title ?? this.title,
      effectiveDate: effectiveDate ?? this.effectiveDate,
      sections: sections ?? this.sections,
      source: source ?? this.source,
    );
  }

  /// True when the document carries usable policy content.
  bool get isUsable => title.isNotEmpty && sections.isNotEmpty;

  Map<String, Object?> toJson() => {
    'title': title,
    'effectiveDate': effectiveDate,
    'sections': [for (final section in sections) section.toJson()],
  };

  /// Rebuilds a stored document. Always reports [PrivacyPolicySource.bundled]
  /// for cached copies unless [source] overrides it.
  static PrivacyPolicyDocument? fromJson(
    Object? json, {
    PrivacyPolicySource source = PrivacyPolicySource.bundled,
  }) {
    if (json is! Map) {
      return null;
    }
    final Object? title = json['title'];
    final Object? effectiveDate = json['effectiveDate'];
    final Object? rawSections = json['sections'];
    if (title is! String || rawSections is! List) {
      return null;
    }
    final sections = <PrivacyPolicySection>[];
    for (final entry in rawSections) {
      final section = PrivacyPolicySection.fromJson(entry);
      if (section != null) {
        sections.add(section);
      }
    }
    final document = PrivacyPolicyDocument(
      title: title,
      effectiveDate: effectiveDate is String ? effectiveDate : null,
      sections: sections,
      source: source,
    );
    return document.isUsable ? document : null;
  }
}
