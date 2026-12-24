import 'dart:math' as math;

import '../models/active_piece.dart';
import '../models/block_type.dart';
import '../models/difficulty_profile.dart';

/// Generates fair, progressively richer piece streams with per-spawn speed variation.
///
/// - At Levels 1–2, draws strictly from a shuffled classic 7-bag so every classic
///   tetromino appears evenly.
/// - At Level 3+, mixes classic bag draws with an unlocked extended-shape bag
///   according to [DifficultyProfile.extendedPieceRatio], while also assigning
///   a controlled per-piece [QueuedPiece.speedFactor] when
///   [DifficultyProfile.speedVariance] > 0.
class ProgressivePieceBag {
  ProgressivePieceBag({math.Random? random}) : _random = random ?? math.Random();

  final math.Random _random;
  final List<BlockType> _classicQueue = <BlockType>[];
  final List<BlockType> _extendedQueue = <BlockType>[];
  int _lastExtendedLevel = 0;

  void reset() {
    _classicQueue.clear();
    _extendedQueue.clear();
    _lastExtendedLevel = 0;
  }

  QueuedPiece nextPiece(DifficultyProfile difficulty) {
    final type = _drawType(difficulty);
    final speedFactor = _drawSpeedFactor(difficulty, type);
    final isFastSpawn = difficulty.hasDynamicSpawnSpeed && speedFactor <= 0.88;

    return QueuedPiece(
      type: type,
      speedFactor: speedFactor,
      isFastSpawn: isFastSpawn,
    );
  }

  BlockType _drawType(DifficultyProfile difficulty) {
    if (!difficulty.hasExtendedShapes) {
      return _drawClassic();
    }

    final pickExtended = _random.nextDouble() < difficulty.extendedPieceRatio;
    if (!pickExtended) {
      return _drawClassic();
    }

    return _drawExtended(difficulty);
  }

  BlockType _drawClassic() {
    if (_classicQueue.isEmpty) {
      _classicQueue.addAll(BlockType.classicPieces);
      _classicQueue.shuffle(_random);
    }
    return _classicQueue.removeLast();
  }

  BlockType _drawExtended(DifficultyProfile difficulty) {
    final unlocked = difficulty.unlockedExtendedPieces;
    if (_extendedQueue.isEmpty || _lastExtendedLevel != difficulty.level) {
      _extendedQueue
        ..clear()
        ..addAll(unlocked)
        ..shuffle(_random);
      _lastExtendedLevel = difficulty.level;
    }
    return _extendedQueue.removeLast();
  }

  double _drawSpeedFactor(DifficultyProfile difficulty, BlockType type) {
    if (!difficulty.hasDynamicSpawnSpeed) {
      return 1.0;
    }

    final variance = difficulty.speedVariance;
    // Sample from [1 - variance, 1 + variance] with slight bias toward faster
    // drops for extended pieces on higher levels.
    final normalized = (_random.nextDouble() * 2.0) - 1.0; // [-1, 1]
    final bias = type.isClassic ? 0.0 : -0.04;
    final factor = (1.0 + (normalized * variance) + bias).clamp(0.75, 1.25);
    return double.parse(factor.toStringAsFixed(2));
  }
}
