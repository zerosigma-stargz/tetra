/// Single entry in the local Top 3 leaderboard.
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.username,
    required this.score,
    required this.level,
    required this.lines,
    required this.recordedAtMs,
  });

  final String username;
  final int score;
  final int level;
  final int lines;
  final int recordedAtMs;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'username': username,
        'score': score,
        'level': level,
        'lines': lines,
        'recordedAtMs': recordedAtMs,
      };

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      username: (json['username'] as String? ?? 'Andi').trim(),
      score: (json['score'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      lines: (json['lines'] as num?)?.toInt() ?? 0,
      recordedAtMs: (json['recordedAtMs'] as num?)?.toInt() ?? 0,
    );
  }
}
