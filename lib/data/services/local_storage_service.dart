/// Minimal key-value storage contract enabling deterministic in-memory tests.
abstract class KeyValueStore {
  String? getString(String key);
  int? getInt(String key);
  Future<void> setString(String key, String value);
  Future<void> setInt(String key, int value);
}

/// Lightweight in-memory store for unit and widget tests.
class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, Object> _data = <String, Object>{};

  @override
  String? getString(String key) => _data[key] as String?;

  @override
  int? getInt(String key) => _data[key] as int?;

  @override
  Future<void> setString(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<void> setInt(String key, int value) async {
    _data[key] = value;
  }
}

/// Low-level local storage wrapper using the canonical TETRA keys.
class LocalStorageService {
  LocalStorageService(this._store);

  static const String themeKey = 'tetra-theme';
  static const String usernameKey = 'tetra-username';
  static const String highScoreKey = 'tetra-high-score';
  static const String bestLevelKey = 'tetra-best-level';
  static const String leaderboardKey = 'tetra-leaderboard';

  final KeyValueStore _store;

  String? readThemeMode() => _store.getString(themeKey);
  Future<void> writeThemeMode(String value) => _store.setString(themeKey, value);

  String? readUsername() => _store.getString(usernameKey);
  Future<void> writeUsername(String value) =>
      _store.setString(usernameKey, value);

  int? readHighScore() => _store.getInt(highScoreKey);
  Future<void> writeHighScore(int value) => _store.setInt(highScoreKey, value);

  int? readBestLevel() => _store.getInt(bestLevelKey);
  Future<void> writeBestLevel(int value) => _store.setInt(bestLevelKey, value);

  String? readLeaderboardJson() => _store.getString(leaderboardKey);
  Future<void> writeLeaderboardJson(String value) =>
      _store.setString(leaderboardKey, value);
}
