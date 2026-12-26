import 'package:test/test.dart';
import 'package:tetra/data/repositories/game_repository.dart';
import 'package:tetra/data/services/local_storage_service.dart';

void main() {
  group('GameRepository', () {
    late InMemoryKeyValueStore store;
    late GameRepository repository;

    setUp(() {
      store = InMemoryKeyValueStore();
      repository = GameRepository(LocalStorageService(store));
    });

    test('defaults username to Andi, trims whitespace, and enforces 16-char cap', () async {
      expect(repository.loadUsername(), 'Andi');

      expect(await repository.saveUsername('   '), 'Andi');
      expect(await repository.saveUsername('  Rifky  '), 'Rifky');
      expect(repository.loadUsername(), 'Rifky');

      final truncated =
          await repository.saveUsername('NamaPemainYangSangatPanjangSekali');
      expect(truncated.length, lessThanOrEqualTo(16));
    });

    test('persists Light and Dark mode preference', () async {
      expect(repository.loadIsDarkMode(), isFalse);

      await repository.saveIsDarkMode(true);
      expect(repository.loadIsDarkMode(), isTrue);

      await repository.saveIsDarkMode(false);
      expect(repository.loadIsDarkMode(), isFalse);
    });

    test('starts with a clean slate (score 0, level 0, empty leaderboard)', () {
      final initial = repository.loadPlayerStats();
      expect(initial.highScore, 0);
      expect(initial.bestLevel, 0);
      expect(initial.leaderboard, isEmpty);
    });

    test('first scored run sets the first record and subsequent lower run triggers Belum Rekor', () async {
      // First game sets #1 record
      final first = await repository.recordGameResult(
        username: 'Rifky',
        score: 2400,
        level: 3,
        lines: 18,
        timestampMs: 1000,
      );

      expect(first.isNewRecord, isTrue);
      expect(first.pointsShortOfRecord, 0);
      expect(first.highScore, 2400);
      expect(first.newEntryIndex, 0);
      expect(first.leaderboard, hasLength(1));
      expect(first.leaderboard.first.username, 'Rifky');

      // Second game scores lower -> Belum Rekor, ranks #2
      final second = await repository.recordGameResult(
        username: 'Dina',
        score: 1800,
        level: 2,
        lines: 10,
        timestampMs: 2000,
      );

      expect(second.isNewRecord, isFalse);
      expect(second.pointsShortOfRecord, 600);
      expect(second.highScore, 2400);
      expect(second.newEntryIndex, 1);
      expect(second.leaderboard, hasLength(2));
      expect(second.leaderboard[0].username, 'Rifky');
      expect(second.leaderboard[1].username, 'Dina');
    });

    test('caps local leaderboard to Top 3 and persists across sessions', () async {
      await repository.recordGameResult(
        username: 'A',
        score: 1000,
        level: 1,
        lines: 5,
        timestampMs: 1,
      );
      await repository.recordGameResult(
        username: 'B',
        score: 3000,
        level: 3,
        lines: 16,
        timestampMs: 2,
      );
      await repository.recordGameResult(
        username: 'C',
        score: 2000,
        level: 2,
        lines: 10,
        timestampMs: 3,
      );
      final fourth = await repository.recordGameResult(
        username: 'Naufal',
        score: 5400,
        level: 5,
        lines: 34,
        timestampMs: 4,
      );

      expect(fourth.isNewRecord, isTrue);
      expect(fourth.newEntryIndex, 0);
      expect(fourth.leaderboard, hasLength(3));
      expect(
        fourth.leaderboard.map((e) => e.username).toList(),
        <String>['Naufal', 'B', 'C'],
      );

      // Re-open repository on same store -> persisted!
      final reloaded = GameRepository(LocalStorageService(store));
      final stats = reloaded.loadPlayerStats();
      expect(stats.username, 'Naufal');
      expect(stats.highScore, 5400);
      expect(stats.bestLevel, 5);
      expect(stats.leaderboard, hasLength(3));
      expect(stats.leaderboard.first.username, 'Naufal');
    });

    test('resetLeaderboard wipes records & Top 3 back to 0 while keeping username & theme', () async {
      await repository.saveIsDarkMode(true);
      await repository.recordGameResult(
        username: 'Rifky',
        score: 3200,
        level: 4,
        lines: 24,
        timestampMs: 100,
      );
      await repository.recordGameResult(
        username: 'Kiki',
        score: 1800,
        level: 2,
        lines: 12,
        timestampMs: 200,
      );

      expect(repository.loadPlayerStats().highScore, 3200);
      expect(repository.loadPlayerStats().leaderboard, hasLength(2));

      await repository.resetLeaderboard();

      final afterReset = repository.loadPlayerStats();
      expect(afterReset.highScore, 0);
      expect(afterReset.bestLevel, 0);
      expect(afterReset.leaderboard, isEmpty);
      // Preserves user preferences
      expect(afterReset.username, 'Kiki');
      expect(repository.loadIsDarkMode(), isTrue);

      // Persisted across reload
      final reloaded = GameRepository(LocalStorageService(store));
      final reloadedStats = reloaded.loadPlayerStats();
      expect(reloadedStats.highScore, 0);
      expect(reloadedStats.bestLevel, 0);
      expect(reloadedStats.leaderboard, isEmpty);
      expect(reloadedStats.username, 'Kiki');
      expect(reloaded.loadIsDarkMode(), isTrue);
    });
  });
}
