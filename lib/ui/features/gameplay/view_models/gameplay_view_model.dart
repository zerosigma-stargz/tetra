import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../data/repositories/game_repository.dart';
import '../../../../domain/engine/tetris_engine.dart';
import '../../../../domain/models/game_state.dart';
import '../../../../domain/models/player_stats.dart';

/// ViewModel orchestrating [TetrisEngine], haptics, and Game Over persistence.
class GameplayViewModel extends ChangeNotifier {
  GameplayViewModel({
    required GameRepository repository,
    required this.username,
    required this.onGameCompleted,
    TetrisEngine? engine,
    this.enableHaptics = true,
  })  : _repository = repository,
        _engine = engine ?? TetrisEngine(),
        _storedHighScore = repository.loadPlayerStats().highScore;

  final GameRepository _repository;
  final TetrisEngine _engine;
  final String username;
  final void Function(GameResultSummary summary) onGameCompleted;
  final bool enableHaptics;

  int _storedHighScore;
  bool _resultSubmitted = false;

  GameState get state => _engine.state;
  int get liveHighScore => math.max(_storedHighScore, _engine.state.score);

  void startNewGame({int startingLevel = 1}) {
    _storedHighScore = _repository.loadPlayerStats().highScore;
    _resultSubmitted = false;
    _engine.startNewGame(startingLevel: startingLevel);
    notifyListeners();
  }

  void onTick(Duration delta) {
    if (_engine.state.isPaused || _engine.state.isGameOver) return;
    _engine.tick(delta.inMicroseconds / 1000.0);
    _processEvents();
    notifyListeners();
  }

  void moveLeft() {
    if (_engine.moveLeft()) {
      _processEvents();
      notifyListeners();
    }
  }

  void moveRight() {
    if (_engine.moveRight()) {
      _processEvents();
      notifyListeners();
    }
  }

  void rotate() {
    if (_engine.rotateClockwise()) {
      _processEvents();
      notifyListeners();
    }
  }

  void softDropStep() {
    if (_engine.softDropStep()) {
      _processEvents();
      notifyListeners();
    }
  }

  void hardDrop() {
    _engine.hardDrop();
    _processEvents();
    notifyListeners();
  }

  void togglePause() {
    if (_engine.state.isPaused) {
      _engine.resume();
    } else if (_engine.state.isRunning) {
      _engine.pause();
    }
    notifyListeners();
  }

  void pauseIfRunning() {
    if (_engine.state.isRunning) {
      _engine.pause();
      notifyListeners();
    }
  }

  void resume() {
    if (_engine.state.isPaused) {
      _engine.resume();
      notifyListeners();
    }
  }

  Future<void> finishGameNow() async {
    _engine.finishImmediately();
    _processEvents();
    notifyListeners();
  }

  void _processEvents() {
    final events = _engine.drainEvents();
    for (final event in events) {
      if (enableHaptics) {
        switch (event) {
          case EngineEvent.moved:
          case EngineEvent.rotated:
            HapticFeedback.selectionClick();
          case EngineEvent.softDropped:
            HapticFeedback.lightImpact();
          case EngineEvent.hardDropped:
          case EngineEvent.linesCleared:
            HapticFeedback.mediumImpact();
          case EngineEvent.levelUp:
            HapticFeedback.heavyImpact();
          case EngineEvent.pieceLocked:
          case EngineEvent.gameOver:
            break;
        }
      }

      if (event == EngineEvent.gameOver && !_resultSubmitted) {
        _resultSubmitted = true;
        _submitGameResult();
      }
    }
  }

  Future<void> _submitGameResult() async {
    final snapshot = _engine.state;
    final summary = await _repository.recordGameResult(
      username: username,
      score: snapshot.score,
      level: snapshot.level,
      lines: snapshot.lines,
    );
    _storedHighScore = summary.highScore;
    onGameCompleted(summary);
  }
}
