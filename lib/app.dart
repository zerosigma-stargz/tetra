import 'package:flutter/material.dart';

import 'data/repositories/game_repository.dart';
import 'domain/models/player_stats.dart';
import 'ui/core/theme/tetra_theme.dart';
import 'ui/features/game_over/views/game_over_screen.dart';
import 'ui/features/gameplay/views/gameplay_screen.dart';
import 'ui/features/title/view_models/title_view_model.dart';
import 'ui/features/title/views/title_screen.dart';

/// Root TETRA Flutter application wiring synchronized theme & linear screen flow.
class TetraApp extends StatefulWidget {
  const TetraApp({
    super.key,
    required this.repository,
    this.themeController,
  });

  final GameRepository repository;
  final ThemeController? themeController;

  @override
  State<TetraApp> createState() => _TetraAppState();
}

class _TetraAppState extends State<TetraApp> {
  late final ThemeController _themeController;
  late final bool _ownsThemeController;
  late final TitleViewModel _titleViewModel;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    if (widget.themeController != null) {
      _themeController = widget.themeController!;
      _ownsThemeController = false;
    } else {
      _themeController = ThemeController(repository: widget.repository);
      _ownsThemeController = true;
    }
    _titleViewModel = TitleViewModel(repository: widget.repository);
  }

  @override
  void dispose() {
    _titleViewModel.dispose();
    if (_ownsThemeController) {
      _themeController.dispose();
    }
    super.dispose();
  }

  Future<void> _openGameplay(String username) async {
    final nav = _navigatorKey.currentState;
    if (nav == null) return;

    await nav.push<void>(
      MaterialPageRoute<void>(
        builder: (context) => GameplayScreen(
          repository: widget.repository,
          themeController: _themeController,
          username: username,
          onGameOver: (summary) => _replaceWithGameOver(summary),
        ),
      ),
    );
    _titleViewModel.refreshStats();
  }

  void _replaceWithGameOver(GameResultSummary summary) {
    final nav = _navigatorKey.currentState;
    if (nav == null) return;

    nav.pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (context) => GameOverScreen(
          result: summary,
          themeController: _themeController,
          onResetLeaderboard: () async {
            await widget.repository.resetLeaderboard();
            _titleViewModel.refreshStats();
          },
          onRetry: () {
            nav.pushReplacement<void, void>(
              MaterialPageRoute<void>(
                builder: (_) => GameplayScreen(
                  repository: widget.repository,
                  themeController: _themeController,
                  username: summary.username,
                  onGameOver: (nextSummary) =>
                      _replaceWithGameOver(nextSummary),
                ),
              ),
            );
          },
          onReturnHome: () {
            nav.pop();
            _titleViewModel.refreshStats();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'TETRA',
          debugShowCheckedModeBanner: false,
          navigatorKey: _navigatorKey,
          theme: TetraTheme.light(),
          darkTheme: TetraTheme.dark(),
          themeMode: _themeController.themeMode,
          themeAnimationDuration: TetraTheme.themeSwitchDuration,
          themeAnimationCurve: TetraTheme.themeSwitchCurve,
          home: TitleScreen(
            viewModel: _titleViewModel,
            themeController: _themeController,
            onStartGame: _openGameplay,
          ),
        );
      },
    );
  }
}
