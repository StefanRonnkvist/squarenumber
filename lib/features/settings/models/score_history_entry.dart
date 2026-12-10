/// Serializable leaderboard row shared by the app shell and settings view.
class ScoreHistoryEntryData {
  const ScoreHistoryEntryData({
    required this.score,
    required this.speedMultiplier,
    required this.layout,
    this.isCurrent = false,
  });

  final int score;
  final double speedMultiplier;
  final String layout;
  final bool isCurrent;

  Map<String, Object> toJson() {
    return {
      'score': score,
      'speedMultiplier': speedMultiplier,
      'layout': layout,
      'isCurrent': isCurrent,
    };
  }

  factory ScoreHistoryEntryData.fromJson(Map<String, dynamic> json) {
    // Tolerant defaults allow older or partially malformed history records to
    // load without discarding the rest of the leaderboard.
    final rawScore = json['score'];
    final rawSpeedMultiplier = json['speedMultiplier'];
    final rawLayout = json['layout'];
    final rawIsCurrent = json['isCurrent'];

    return ScoreHistoryEntryData(
      score: rawScore is int ? rawScore : 0,
      speedMultiplier: rawSpeedMultiplier is num
          ? rawSpeedMultiplier.toDouble()
          : 0,
      layout: rawLayout is String && rawLayout.isNotEmpty
          ? rawLayout
          : 'Unknown',
      isCurrent: rawIsCurrent is bool ? rawIsCurrent : false,
    );
  }

  ScoreHistoryEntryData copyWith({
    int? score,
    double? speedMultiplier,
    String? layout,
    bool? isCurrent,
  }) {
    return ScoreHistoryEntryData(
      score: score ?? this.score,
      speedMultiplier: speedMultiplier ?? this.speedMultiplier,
      layout: layout ?? this.layout,
      isCurrent: isCurrent ?? this.isCurrent,
    );
  }
}
