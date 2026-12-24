import 'active_piece.dart';
import 'block_type.dart';
import 'difficulty_profile.dart';

/// Lifecycle states of a TETRA gameplay session.
enum GameStatus {
  ready,
  playing,
  clearing,
  spawning,
  paused,
  gameOver,
}

/// Immutable snapshot emitted by [TetrisEngine] for UI rendering.
class GameState {
  const GameState({
    required this.board,
    required this.activePiece,
    required this.ghostRow,
    required this.nextPiece,
    required this.score,
    required this.level,
    required this.lines,
    required this.combo,
    required this.status,
    required this.difficulty,
    required this.clearingRows,
    required this.levelBanner,
    required this.piecesSpawned,
  });

  final List<List<BlockType?>> board;
  final ActivePiece? activePiece;
  final int? ghostRow;
  final QueuedPiece nextPiece;
  final int score;
  final int level;
  final int lines;
  final int combo;
  final GameStatus status;
  final DifficultyProfile difficulty;
  final List<int> clearingRows;
  final String? levelBanner;
  final int piecesSpawned;

  bool get isPaused => status == GameStatus.paused;
  bool get isGameOver => status == GameStatus.gameOver;
  bool get isRunning =>
      status == GameStatus.playing ||
      status == GameStatus.clearing ||
      status == GameStatus.spawning;
}
