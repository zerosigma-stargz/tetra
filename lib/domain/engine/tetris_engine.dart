import 'dart:math' as math;

import '../models/active_piece.dart';
import '../models/block_type.dart';
import '../models/difficulty_profile.dart';
import '../models/game_state.dart';
import '../models/tetromino_shape.dart';
import 'difficulty_scaler.dart';
import 'piece_bag.dart';

/// Events emitted during [TetrisEngine] updates for haptics and visual feedback.
enum EngineEvent {
  moved,
  rotated,
  softDropped,
  hardDropped,
  pieceLocked,
  linesCleared,
  levelUp,
  gameOver,
}

/// Pure Dart 10x20 2D Tetris engine with progressive difficulty & spawn speed variation.
class TetrisEngine {
  TetrisEngine({
    math.Random? random,
    this.rows = 20,
    this.cols = 10,
  }) : _bag = ProgressivePieceBag(random: random) {
    _board = _createEmptyBoard();
    _difficulty = DifficultyScaler.forLevel(1);
    _nextPiece = _bag.nextPiece(_difficulty);
  }

  static const int clearFlashDurationMs = 150;
  static const int levelBannerDurationMs = 2200;
  static const int maxLockResets = 15;

  /// Generalized wall-kick table supporting both 4-cell tetrominoes and 5-cell pentominoes.
  static const List<CellOffset> _wallKicks = <CellOffset>[
    CellOffset(0, 0),
    CellOffset(0, -1),
    CellOffset(0, 1),
    CellOffset(0, -2),
    CellOffset(0, 2),
    CellOffset(-1, 0),
    CellOffset(-1, -1),
    CellOffset(-1, 1),
    CellOffset(-2, 0),
  ];

  final int rows;
  final int cols;
  final ProgressivePieceBag _bag;

  late List<List<BlockType?>> _board;
  late DifficultyProfile _difficulty;
  late QueuedPiece _nextPiece;

  ActivePiece? _activePiece;
  GameStatus _status = GameStatus.ready;
  int _score = 0;
  int _level = 1;
  int _lines = 0;
  int _combo = 0;
  int _piecesSpawned = 0;

  double _gravityAccumulatorMs = 0;
  double _lockAccumulatorMs = 0;
  int _lockResets = 0;
  double _spawnRemainingMs = 0;
  double _clearFlashRemainingMs = 0;
  List<int> _clearingRows = const <int>[];
  String? _levelBanner;
  double _levelBannerRemainingMs = 0;

  final List<EngineEvent> _pendingEvents = <EngineEvent>[];

  GameState get state => GameState(
        board: List<List<BlockType?>>.unmodifiable(
          _board.map((row) => List<BlockType?>.unmodifiable(row)),
        ),
        activePiece: _activePiece,
        ghostRow: _computeGhostRow(),
        nextPiece: _nextPiece,
        score: _score,
        level: _level,
        lines: _lines,
        combo: _combo,
        status: _status,
        difficulty: _difficulty,
        clearingRows: List<int>.unmodifiable(_clearingRows),
        levelBanner: _levelBanner,
        piecesSpawned: _piecesSpawned,
      );

  /// Returns and clears engine events raised since the last drain.
  List<EngineEvent> drainEvents() {
    if (_pendingEvents.isEmpty) return const <EngineEvent>[];
    final drained = List<EngineEvent>.unmodifiable(_pendingEvents);
    _pendingEvents.clear();
    return drained;
  }

  /// Starts a fresh session from Level 1.
  void startNewGame({int startingLevel = 1}) {
    _bag.reset();
    _board = _createEmptyBoard();
    _level = startingLevel < 1 ? 1 : startingLevel;
    _lines = (_level - 1) * DifficultyScaler.linesPerLevel;
    _score = 0;
    _combo = 0;
    _piecesSpawned = 0;
    _difficulty = DifficultyScaler.forLevel(_level);
    _gravityAccumulatorMs = 0;
    _lockAccumulatorMs = 0;
    _lockResets = 0;
    _spawnRemainingMs = 0;
    _clearFlashRemainingMs = 0;
    _clearingRows = const <int>[];
    _levelBanner = null;
    _levelBannerRemainingMs = 0;
    _pendingEvents.clear();

    final firstPiece = _bag.nextPiece(_difficulty);
    _nextPiece = _bag.nextPiece(_difficulty);
    _spawnPiece(firstPiece);
  }

  void pause() {
    if (_status == GameStatus.playing ||
        _status == GameStatus.spawning ||
        _status == GameStatus.clearing) {
      _status = GameStatus.paused;
    }
  }

  void resume() {
    if (_status != GameStatus.paused) return;
    if (_clearingRows.isNotEmpty) {
      _status = GameStatus.clearing;
    } else if (_activePiece == null) {
      _status = GameStatus.spawning;
    } else {
      _status = GameStatus.playing;
    }
  }

  void finishImmediately() {
    if (_status == GameStatus.gameOver) return;
    _status = GameStatus.gameOver;
    _pendingEvents.add(EngineEvent.gameOver);
  }

  /// Advances game physics by [elapsedMs] milliseconds (clamped for frame drops).
  void tick(double elapsedMs) {
    if (elapsedMs <= 0) return;
    final dt = elapsedMs.clamp(0.0, 120.0);

    if (_levelBanner != null) {
      _levelBannerRemainingMs -= dt;
      if (_levelBannerRemainingMs <= 0) {
        _levelBanner = null;
        _levelBannerRemainingMs = 0;
      }
    }

    if (_status == GameStatus.paused ||
        _status == GameStatus.gameOver ||
        _status == GameStatus.ready) {
      return;
    }

    if (_status == GameStatus.clearing) {
      _clearFlashRemainingMs -= dt;
      if (_clearFlashRemainingMs <= 0) {
        _commitLineClear();
      }
      return;
    }

    if (_status == GameStatus.spawning) {
      _spawnRemainingMs -= dt;
      if (_spawnRemainingMs <= 0) {
        final queued = _nextPiece;
        _nextPiece = _bag.nextPiece(_difficulty);
        _spawnPiece(queued);
      }
      return;
    }

    final piece = _activePiece;
    if (piece == null) return;

    final effectiveGravity = _effectiveGravityMs(piece);
    final isGrounded = !_canPlace(piece.copyWith(row: piece.row + 1));

    if (isGrounded) {
      _lockAccumulatorMs += dt;
      if (_lockAccumulatorMs >= _difficulty.lockDelayMs) {
        _lockActivePiece();
      }
      return;
    }

    _lockAccumulatorMs = 0;
    _gravityAccumulatorMs += dt;

    while (_gravityAccumulatorMs >= effectiveGravity) {
      _gravityAccumulatorMs -= effectiveGravity;
      final current = _activePiece;
      if (current == null || _status != GameStatus.playing) break;

      final moved = current.copyWith(row: current.row + 1);
      if (_canPlace(moved)) {
        _activePiece = moved;
      } else {
        _gravityAccumulatorMs = 0;
        break;
      }
    }
  }

  bool moveLeft() => _tryMoveHorizontal(-1);

  bool moveRight() => _tryMoveHorizontal(1);

  bool _tryMoveHorizontal(int deltaCol) {
    if (_status != GameStatus.playing || _activePiece == null) return false;
    final candidate = _activePiece!.copyWith(col: _activePiece!.col + deltaCol);
    if (!_canPlace(candidate)) return false;

    _activePiece = candidate;
    _resetLockIfAllowed();
    _pendingEvents.add(EngineEvent.moved);
    return true;
  }

  bool rotateClockwise() {
    if (_status != GameStatus.playing || _activePiece == null) return false;
    final piece = _activePiece!;
    final nextRotation = (piece.rotation + 1) % 4;

    for (final kick in _wallKicks) {
      final candidate = piece.copyWith(
        rotation: nextRotation,
        row: piece.row + kick.row,
        col: piece.col + kick.col,
      );
      if (_canPlace(candidate)) {
        _activePiece = candidate;
        _resetLockIfAllowed();
        _pendingEvents.add(EngineEvent.rotated);
        return true;
      }
    }
    return false;
  }

  /// Drops active piece by one row, awarding +1 point.
  bool softDropStep() {
    if (_status != GameStatus.playing || _activePiece == null) return false;
    final candidate = _activePiece!.copyWith(row: _activePiece!.row + 1);
    if (_canPlace(candidate)) {
      _activePiece = candidate;
      _score += 1;
      _gravityAccumulatorMs = 0;
      _lockAccumulatorMs = 0;
      _pendingEvents.add(EngineEvent.softDropped);
      return true;
    }
    return false;
  }

  /// Instantly drops active piece to its ghost landing position and locks it.
  int hardDrop() {
    if (_status != GameStatus.playing || _activePiece == null) return 0;
    final piece = _activePiece!;
    final targetRow = _computeGhostRow() ?? piece.row;
    final distance = math.max(0, targetRow - piece.row);

    _activePiece = piece.copyWith(row: targetRow);
    _score += distance * 2;
    _pendingEvents.add(EngineEvent.hardDropped);
    _lockActivePiece();
    return distance;
  }

  /// Exposes effective fall interval in milliseconds for testing & telemetry.
  int effectiveGravityForActivePiece() {
    final piece = _activePiece;
    if (piece == null) return _difficulty.baseGravityMs;
    return _effectiveGravityMs(piece);
  }

  /// Seeds a deterministic board state for unit testing line clears & level ups.
  void seedForTesting({
    required List<List<BlockType?>> board,
    required ActivePiece activePiece,
    int level = 1,
    int lines = 0,
    int score = 0,
    int combo = 0,
  }) {
    _board = board.map((row) => List<BlockType?>.from(row)).toList();
    _activePiece = activePiece;
    _level = level;
    _lines = lines;
    _score = score;
    _combo = combo;
    _difficulty = DifficultyScaler.forLevel(_level);
    _status = GameStatus.playing;
    _clearingRows = const <int>[];
    _clearFlashRemainingMs = 0;
    _spawnRemainingMs = 0;
    _gravityAccumulatorMs = 0;
    _lockAccumulatorMs = 0;
    _pendingEvents.clear();
  }

  int _effectiveGravityMs(ActivePiece piece) {
    return (piece.speedFactor * _difficulty.baseGravityMs)
        .round()
        .clamp(65, 950);
  }

  int _effectiveSpawnDelayMs(QueuedPiece upcoming) {
    final comboTighten = math.min(_combo * 12, 60);
    final scaled =
        ((_difficulty.spawnDelayMs - comboTighten) * upcoming.speedFactor)
            .round();
    return scaled.clamp(30, 260);
  }

  void _spawnPiece(QueuedPiece queued) {
    final shape = TetrominoShape.of(queued.type);
    final topPadding = _topEmptyRows(shape);
    final spawnCol = (cols - shape.boxSize) ~/ 2;
    final spawnRow = -topPadding;

    final spawned = ActivePiece(
      type: queued.type,
      rotation: 0,
      row: spawnRow,
      col: spawnCol,
      speedFactor: queued.speedFactor,
      isFastSpawn: queued.isFastSpawn,
    );

    if (!_canPlace(spawned)) {
      _activePiece = spawned;
      _status = GameStatus.gameOver;
      _pendingEvents.add(EngineEvent.gameOver);
      return;
    }

    _activePiece = spawned;
    _piecesSpawned += 1;
    _gravityAccumulatorMs = 0;
    _lockAccumulatorMs = 0;
    _lockResets = 0;
    _status = GameStatus.playing;
  }

  void _lockActivePiece() {
    final piece = _activePiece;
    if (piece == null) return;

    var toppedOut = false;
    for (final cell in piece.absoluteCells) {
      if (cell.row < 0) {
        toppedOut = true;
        continue;
      }
      if (cell.row < rows && cell.col >= 0 && cell.col < cols) {
        _board[cell.row][cell.col] = piece.type;
      }
    }

    _activePiece = null;
    _gravityAccumulatorMs = 0;
    _lockAccumulatorMs = 0;
    _lockResets = 0;
    _pendingEvents.add(EngineEvent.pieceLocked);

    if (toppedOut) {
      _status = GameStatus.gameOver;
      _pendingEvents.add(EngineEvent.gameOver);
      return;
    }

    final completed = _findFullRows();
    if (completed.isNotEmpty) {
      _clearingRows = completed;
      _clearFlashRemainingMs = clearFlashDurationMs.toDouble();
      _status = GameStatus.clearing;
      _pendingEvents.add(EngineEvent.linesCleared);
    } else {
      _combo = 0;
      _enterSpawnDelay();
    }
  }

  void _commitLineClear() {
    final clearedCount = _clearingRows.length;
    if (clearedCount == 0) {
      _enterSpawnDelay();
      return;
    }

    final clearedSet = _clearingRows.toSet();
    final remaining = <List<BlockType?>>[];
    for (var r = 0; r < rows; r++) {
      if (!clearedSet.contains(r)) {
        remaining.add(_board[r]);
      }
    }
    while (remaining.length < rows) {
      remaining.insert(0, List<BlockType?>.filled(cols, null));
    }
    _board = remaining;
    _clearingRows = const <int>[];

    _combo += 1;
    _lines += clearedCount;
    _score += _calculateLineScore(clearedCount, _level, _combo);

    final newLevel = DifficultyScaler.levelForLines(_lines);
    if (newLevel > _level) {
      _level = newLevel;
      _difficulty = DifficultyScaler.forLevel(_level);
      final paddedLevel = _level.toString().padLeft(2, '0');
      _levelBanner = 'LEVEL $paddedLevel • ${_difficulty.tierLabel}';
      _levelBannerRemainingMs = levelBannerDurationMs.toDouble();
      _pendingEvents.add(EngineEvent.levelUp);
    }

    _enterSpawnDelay();
  }

  void _enterSpawnDelay() {
    _spawnRemainingMs = _effectiveSpawnDelayMs(_nextPiece).toDouble();
    _status = GameStatus.spawning;
  }

  int _calculateLineScore(int clearedCount, int currentLevel, int comboCount) {
    final basePoints = switch (clearedCount) {
      1 => 100,
      2 => 300,
      3 => 500,
      4 => 800,
      _ => 1200, // 5-line clear possible with Long-I pentomino!
    };
    final comboBonus = comboCount > 1 ? (comboCount - 1) * 50 * currentLevel : 0;
    return (basePoints * currentLevel) + comboBonus;
  }

  List<int> _findFullRows() {
    final full = <int>[];
    for (var r = 0; r < rows; r++) {
      if (_board[r].every((cell) => cell != null)) {
        full.add(r);
      }
    }
    return full;
  }

  void _resetLockIfAllowed() {
    if (_activePiece == null) return;
    final grounded = !_canPlace(_activePiece!.copyWith(row: _activePiece!.row + 1));
    if (grounded && _lockResets < maxLockResets) {
      _lockAccumulatorMs = 0;
      _lockResets += 1;
    }
  }

  int? _computeGhostRow() {
    final piece = _activePiece;
    if (piece == null) return null;

    var testRow = piece.row;
    while (_canPlace(piece.copyWith(row: testRow + 1))) {
      testRow += 1;
    }
    return testRow;
  }

  bool _canPlace(ActivePiece candidate) {
    for (final cell in candidate.absoluteCells) {
      if (cell.col < 0 || cell.col >= cols) return false;
      if (cell.row >= rows) return false;
      if (cell.row >= 0 && _board[cell.row][cell.col] != null) return false;
    }
    return true;
  }

  int _topEmptyRows(TetrominoShape shape) {
    final cells = shape.cellsForRotation(0);
    var minRow = shape.boxSize;
    for (final cell in cells) {
      if (cell.row < minRow) minRow = cell.row;
    }
    return minRow == shape.boxSize ? 0 : minRow;
  }

  List<List<BlockType?>> _createEmptyBoard() {
    return List<List<BlockType?>>.generate(
      rows,
      (_) => List<BlockType?>.filled(cols, null),
    );
  }
}
