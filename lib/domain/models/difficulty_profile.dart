import 'block_type.dart';

/// Immutable difficulty parameters for a specific TETRA level.
class DifficultyProfile {
  const DifficultyProfile({
    required this.level,
    required this.tierLabel,
    required this.tierHint,
    required this.baseGravityMs,
    required this.spawnDelayMs,
    required this.lockDelayMs,
    required this.extendedPieceRatio,
    required this.speedVariance,
    required this.unlockedExtendedPieces,
  });

  final int level;
  final String tierLabel;
  final String tierHint;

  /// Base milliseconds between automatic downward row steps.
  final int baseGravityMs;

  /// Entry delay (ARE) in milliseconds between a piece locking and the next spawning.
  final int spawnDelayMs;

  /// Grace window in milliseconds before a grounded piece locks permanently.
  final int lockDelayMs;

  /// Probability (0.0 to 1.0) that a newly drawn piece comes from the extended pool.
  final double extendedPieceRatio;

  /// Max fractional deviation (±) applied to per-piece drop & spawn cadence.
  final double speedVariance;

  /// Extended non-classic shapes unlocked at this level.
  final List<BlockType> unlockedExtendedPieces;

  bool get hasExtendedShapes =>
      extendedPieceRatio > 0 && unlockedExtendedPieces.isNotEmpty;

  bool get hasDynamicSpawnSpeed => speedVariance > 0;
}
