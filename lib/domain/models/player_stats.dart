import 'leaderboard_entry.dart';

/// Persisted profile and records for local TETRA play.
class PlayerStats {
  const PlayerStats({
    required this.username,
    required this.highScore,
    required this.bestLevel,
    required this.leaderboard,
  });

  final String username;
  final int highScore;
  final int bestLevel;
  final List<LeaderboardEntry> leaderboard;

  PlayerStats copyWith({
    String? username,
    int? highScore,
    int? bestLevel,
    List<LeaderboardEntry>? leaderboard,
  }) {
    return PlayerStats(
      username: username ?? this.username,
      highScore: highScore ?? this.highScore,
      bestLevel: bestLevel ?? this.bestLevel,
      leaderboard: leaderboard ?? this.leaderboard,
    );
  }
}

/// Summary produced when a game session finishes and is persisted locally.
class GameResultSummary {
  const GameResultSummary({
    required this.username,
    required this.score,
    required this.level,
    required this.lines,
    required this.previousHighScore,
    required this.highScore,
    required this.isNewRecord,
    required this.pointsShortOfRecord,
    required this.leaderboard,
    required this.newEntryIndex,
  });

  final String username;
  final int score;
  final int level;
  final int lines;
  final int previousHighScore;
  final int highScore;
  final bool isNewRecord;
  final int pointsShortOfRecord;
  final List<LeaderboardEntry> leaderboard;

  /// Index in [leaderboard] (`0..2`) if this run made the Top 3, else `null`.
  final int? newEntryIndex;
}
