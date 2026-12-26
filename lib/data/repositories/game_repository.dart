import 'dart:convert';
import 'dart:math' as math;

import '../../domain/models/leaderboard_entry.dart';
import '../../domain/models/player_stats.dart';
import '../services/local_storage_service.dart';

/// Single source of truth for persisted TETRA theme, username, records, and Top 3 leaderboard.
class GameRepository {
  GameRepository(this._storage);

  static const String defaultUsername = 'Andi';
  static const int maxUsernameLength = 16;
  static const int maxLeaderboardEntries = 3;

  /// Clean slate: starts with an empty local leaderboard (Option C) so the
  /// player's very first scored run establishes their first local record.
  static const List<LeaderboardEntry> defaultLeaderboard = <LeaderboardEntry>[];

  final LocalStorageService _storage;

  bool loadIsDarkMode() {
    return _storage.readThemeMode() == 'dark';
  }

  Future<void> saveIsDarkMode(bool isDark) {
    return _storage.writeThemeMode(isDark ? 'dark' : 'light');
  }

  String loadUsername() {
    return sanitizeUsername(_storage.readUsername());
  }

  Future<String> saveUsername(String raw) async {
    final cleaned = sanitizeUsername(raw);
    await _storage.writeUsername(cleaned);
    return cleaned;
  }

  static String sanitizeUsername(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return defaultUsername;
    if (trimmed.length <= maxUsernameLength) return trimmed;
    return trimmed.substring(0, maxUsernameLength).trim();
  }

  PlayerStats loadPlayerStats() {
    final username = loadUsername();
    final leaderboard = _loadLeaderboard();
    final topScoreFromBoard =
        leaderboard.isNotEmpty ? leaderboard.first.score : 0;
    final storedHighScore = _storage.readHighScore() ?? 0;
    final highScore = math.max(storedHighScore, topScoreFromBoard);

    final topLevelFromBoard = leaderboard.fold<int>(
      0,
      (best, entry) => math.max(best, entry.level),
    );
    final storedBestLevel = _storage.readBestLevel() ?? 0;
    final bestLevel = math.max(storedBestLevel, topLevelFromBoard);

    return PlayerStats(
      username: username,
      highScore: highScore,
      bestLevel: bestLevel,
      leaderboard: leaderboard,
    );
  }

  /// Records a completed game session, updates personal bests & local Top 3 leaderboard.
  Future<GameResultSummary> recordGameResult({
    required String username,
    required int score,
    required int level,
    required int lines,
    int? timestampMs,
  }) async {
    final cleanName = await saveUsername(username);
    final currentStats = loadPlayerStats();
    final previousHighScore = currentStats.highScore;
    final isNewRecord = score > previousHighScore && score > 0;
    final newHighScore = math.max(previousHighScore, score);
    final newBestLevel = math.max(currentStats.bestLevel, level);
    final pointsShort = isNewRecord ? 0 : math.max(0, previousHighScore - score);

    final nowMs = timestampMs ?? DateTime.now().millisecondsSinceEpoch;
    final newEntry = LeaderboardEntry(
      username: cleanName,
      score: score,
      level: level,
      lines: lines,
      recordedAtMs: nowMs,
    );

    final merged = <LeaderboardEntry>[...currentStats.leaderboard];
    if (score > 0) {
      merged.add(newEntry);
    }

    merged.sort((a, b) {
      final scoreDiff = b.score.compareTo(a.score);
      if (scoreDiff != 0) return scoreDiff;
      return b.recordedAtMs.compareTo(a.recordedAtMs);
    });

    final topThree =
        merged.take(maxLeaderboardEntries).toList(growable: false);
    final newEntryIdx = score > 0
        ? topThree.indexWhere(
            (e) => e.recordedAtMs == nowMs && e.username == cleanName,
          )
        : -1;

    await _storage.writeHighScore(newHighScore);
    await _storage.writeBestLevel(newBestLevel);
    await _storage.writeLeaderboardJson(
      jsonEncode(topThree.map((e) => e.toJson()).toList(growable: false)),
    );

    return GameResultSummary(
      username: cleanName,
      score: score,
      level: level,
      lines: lines,
      previousHighScore: previousHighScore,
      highScore: newHighScore,
      isNewRecord: isNewRecord,
      pointsShortOfRecord: pointsShort,
      leaderboard: topThree,
      newEntryIndex: newEntryIdx >= 0 ? newEntryIdx : null,
    );
  }

  /// Resets local Top 3 leaderboard, high score, and best level back to clean slate (0),
  /// while preserving saved username and Light/Dark theme preference.
  Future<void> resetLeaderboard() async {
    await _storage.writeHighScore(0);
    await _storage.writeBestLevel(0);
    await _storage.writeLeaderboardJson(jsonEncode(const <Object>[]));
  }

  List<LeaderboardEntry> _loadLeaderboard() {
    final raw = _storage.readLeaderboardJson();
    if (raw == null || raw.isEmpty) {
      return List<LeaderboardEntry>.unmodifiable(defaultLeaderboard);
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return List<LeaderboardEntry>.unmodifiable(defaultLeaderboard);
      }
      final parsed = decoded
          .whereType<Map<String, dynamic>>()
          .map(LeaderboardEntry.fromJson)
          .toList(growable: false);
      if (parsed.isEmpty) {
        return List<LeaderboardEntry>.unmodifiable(defaultLeaderboard);
      }
      return List<LeaderboardEntry>.unmodifiable(
        parsed.take(maxLeaderboardEntries),
      );
    } catch (_) {
      return List<LeaderboardEntry>.unmodifiable(defaultLeaderboard);
    }
  }
}
