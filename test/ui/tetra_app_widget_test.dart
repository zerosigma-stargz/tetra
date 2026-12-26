import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tetra/app.dart';
import 'package:tetra/data/repositories/game_repository.dart';
import 'package:tetra/data/services/local_storage_service.dart';
import 'package:tetra/domain/models/leaderboard_entry.dart';
import 'package:tetra/domain/models/player_stats.dart';
import 'package:tetra/ui/core/theme/tetra_theme.dart';
import 'package:tetra/ui/features/game_over/views/game_over_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('TETRA Widget Flows', () {
    testWidgets('Title Screen syncs Light/Dark theme toggles and persists username into Gameplay & Game Over', (WidgetTester tester) async {
      final store = InMemoryKeyValueStore();
      final repository = GameRepository(LocalStorageService(store));
      final themeController = ThemeController(repository: repository);

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        TetraApp(
          repository: repository,
          themeController: themeController,
        ),
      );
      await tester.pumpAndSettle();

      // 1. Verify initial Light Mode, Clean-Slate Option C stats, & Title elements
      expect(find.text('TETRA KLASIK'), findsOneWidget);
      expect(find.text('TERANG'), findsOneWidget);
      expect(themeController.isDarkMode, isFalse);
      expect(find.byKey(const Key('title_high_score')), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('00'), findsOneWidget);

      // 2. Toggle Dark Mode via top pill -> switches to GELAP
      await tester.tap(find.byKey(const Key('theme_toggle_pill')));
      await tester.pumpAndSettle();
      expect(find.text('GELAP'), findsOneWidget);
      expect(themeController.isDarkMode, isTrue);
      expect(repository.loadIsDarkMode(), isTrue);

      // 3. Toggle back to Light Mode via footer switch -> synced!
      await tester.tap(find.byKey(const Key('theme_switch_footer')));
      await tester.pumpAndSettle();
      expect(find.text('TERANG'), findsOneWidget);
      expect(themeController.isDarkMode, isFalse);

      // 4. Interactive preview matrix cycles through progressive tiers
      expect(find.text('7 TETROMINO'), findsOneWidget);
      await tester.tap(find.byKey(const Key('preview_matrix_card')));
      await tester.pump();
      expect(find.text('LV 3+ VARIASI'), findsOneWidget);
      await tester.tap(find.byKey(const Key('preview_matrix_card')));
      await tester.pump();
      expect(find.text('LV 5+ PENTOMINO'), findsOneWidget);

      // 5. Edit username on Title Screen -> persists & propagates to Gameplay
      await tester.ensureVisible(find.byKey(const Key('username_input')));
      await tester.enterText(find.byKey(const Key('username_input')), 'Rifky');
      await tester.pump();
      expect(repository.loadUsername(), 'Rifky');

      // 6. Start Gameplay
      await tester.tap(find.byKey(const Key('start_game_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.byKey(const Key('playfield_board')), findsOneWidget);
      final playerLabel = tester.widget<Text>(
        find.byKey(const Key('gameplay_player_username')),
      );
      expect(playerLabel.data, 'Rifky');
      expect(find.text('KLASIK'), findsOneWidget);

      // 7. Pause & Resume overlay works cleanly
      await tester.tap(find.byKey(const Key('pause_btn')));
      await tester.pump();
      expect(find.byKey(const Key('pause_overlay')), findsOneWidget);
      expect(find.text('JEDA'), findsOneWidget);

      await tester.tap(find.byKey(const Key('resume_btn')));
      await tester.pump();
      expect(find.byKey(const Key('pause_overlay')), findsNothing);

      // 8. Tap SELESAI -> transitions to Game Over (BELUM REKOR & empty clean-slate leaderboard since score is 0)
      await tester.tap(find.byKey(const Key('finish_game_btn')));
      await tester.pumpAndSettle();

      expect(find.text('BELUM REKOR'), findsOneWidget);
      expect(find.text('PERMAINAN BERAKHIR'), findsOneWidget);
      expect(find.byKey(const Key('gameover_points_short')), findsOneWidget);
      expect(find.byKey(const Key('empty_leaderboard_message')), findsOneWidget);

      // 9. Return home cleanly
      await tester.tap(find.byKey(const Key('return_home_btn')));
      await tester.pumpAndSettle();
      expect(find.text('TETRA KLASIK'), findsOneWidget);
    });

    testWidgets('GameOverScreen renders REKOR BARU! variant accurately', (WidgetTester tester) async {
      final store = InMemoryKeyValueStore();
      final repository = GameRepository(LocalStorageService(store));
      final themeController = ThemeController(repository: repository);

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const recordResult = GameResultSummary(
        username: 'Andi',
        score: 16240,
        level: 7,
        lines: 64,
        previousHighScore: 14850,
        highScore: 16240,
        isNewRecord: true,
        pointsShortOfRecord: 0,
        leaderboard: <LeaderboardEntry>[
          LeaderboardEntry(
            username: 'Andi',
            score: 16240,
            level: 7,
            lines: 64,
            recordedAtMs: 100,
          ),
          LeaderboardEntry(
            username: 'Rafa',
            score: 14850,
            level: 6,
            lines: 48,
            recordedAtMs: 2,
          ),
          LeaderboardEntry(
            username: 'Dina',
            score: 12410,
            level: 5,
            lines: 40,
            recordedAtMs: 1,
          ),
        ],
        newEntryIndex: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: TetraTheme.light(),
          darkTheme: TetraTheme.dark(),
          home: GameOverScreen(
            result: recordResult,
            themeController: themeController,
            onRetry: () {},
            onReturnHome: () {},
            onResetLeaderboard: () => repository.resetLeaderboard(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('REKOR BARU!'), findsOneWidget);
      expect(find.text('PERMAINAN BERAKHIR'), findsOneWidget);
      expect(find.text('PEMAIN: Andi'), findsOneWidget);
      expect(find.text('Andi (Baru)'), findsOneWidget);
      expect(find.text('16.240'), findsNWidgets(3)); // hero, stat cell, #1 rank
      expect(find.byKey(const Key('reset_leaderboard_btn')), findsOneWidget);

      // Seed repository so we verify persistence gets cleared too
      await repository.recordGameResult(
        username: 'Andi',
        score: 16240,
        level: 7,
        lines: 64,
        timestampMs: 100,
      );

      // Tap reset -> Cancel keeps leaderboard intact
      await tester.ensureVisible(find.byKey(const Key('reset_leaderboard_btn')));
      await tester.tap(find.byKey(const Key('reset_leaderboard_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reset_leaderboard_dialog')), findsOneWidget);
      await tester.tap(find.byKey(const Key('cancel_reset_leaderboard_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Andi (Baru)'), findsOneWidget);
      expect(repository.loadPlayerStats().highScore, 16240);

      // Tap reset -> Confirm wipes leaderboard & updates UI to clean slate
      await tester.tap(find.byKey(const Key('reset_leaderboard_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm_reset_leaderboard_btn')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('empty_leaderboard_message')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('gameover_high_score_stat'))).data,
        '0',
      );
      expect(repository.loadPlayerStats().highScore, 0);
      expect(repository.loadPlayerStats().leaderboard, isEmpty);
    });

    testWidgets('GameOverScreen (BELUM REKOR) resets leaderboard cleanly after confirmation', (WidgetTester tester) async {
      final store = InMemoryKeyValueStore();
      final repository = GameRepository(LocalStorageService(store));
      final themeController = ThemeController(repository: repository);

      await repository.recordGameResult(
        username: 'Rafa',
        score: 14850,
        level: 6,
        lines: 48,
        timestampMs: 100,
      );

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const noRecordResult = GameResultSummary(
        username: 'Andi',
        score: 9620,
        level: 5,
        lines: 38,
        previousHighScore: 14850,
        highScore: 14850,
        isNewRecord: false,
        pointsShortOfRecord: 5230,
        leaderboard: <LeaderboardEntry>[
          LeaderboardEntry(
            username: 'Rafa',
            score: 14850,
            level: 6,
            lines: 48,
            recordedAtMs: 100,
          ),
          LeaderboardEntry(
            username: 'Andi',
            score: 9620,
            level: 5,
            lines: 38,
            recordedAtMs: 200,
          ),
        ],
        newEntryIndex: 1,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: TetraTheme.light(),
          darkTheme: TetraTheme.dark(),
          home: GameOverScreen(
            result: noRecordResult,
            themeController: themeController,
            onRetry: () {},
            onReturnHome: () {},
            onResetLeaderboard: () => repository.resetLeaderboard(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('BELUM REKOR'), findsOneWidget);
      expect(find.text('KURANG 5.230 POIN'), findsOneWidget);
      expect(find.byKey(const Key('reset_leaderboard_btn')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('reset_leaderboard_btn')));
      await tester.tap(find.byKey(const Key('reset_leaderboard_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm_reset_leaderboard_btn')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('empty_leaderboard_message')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('gameover_high_score_stat'))).data,
        '0',
      );
      expect(find.text('KURANG 0 POIN'), findsOneWidget);
      expect(repository.loadPlayerStats().highScore, 0);
      expect(repository.loadPlayerStats().leaderboard, isEmpty);
    });
  });
}
