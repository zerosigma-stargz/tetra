import 'dart:math' as math;

import '../models/block_type.dart';
import '../models/difficulty_profile.dart';

/// Computes progressive speed, spawn cadence, and shape complexity for any level.
///
/// Levels advance every [linesPerLevel] cleared lines so players feel distinct
/// escalation across 4 tiers:
/// - Level 1–2 (`KLASIK`): 7 classic tetrominoes, steady rhythm.
/// - Level 3–4 (`VARIASI`): introduces Mini-L, U-Cup, P-Block + dynamic spawn tempo.
/// - Level 5–6 (`KOMPLEKS`): introduces Plus, W-Stairs, F-Twist + faster spawn cadence.
/// - Level 7+ (`MASTER`): full pentomino set (+ Long-I, Big-T) & high-intensity surge speed.
class DifficultyScaler {
  const DifficultyScaler._();

  static const int linesPerLevel = 8;

  static int levelForLines(int totalLines) {
    if (totalLines <= 0) return 1;
    return (totalLines ~/ linesPerLevel) + 1;
  }

  static DifficultyProfile forLevel(int level) {
    final safeLevel = level < 1 ? 1 : level;
    final unlockedExtended = BlockType.extendedPiecesForLevel(safeLevel);

    // Smooth exponential gravity curve: 780ms at Lv 1 -> ~85ms floor at Lv 15+.
    final rawGravity = (780 * math.pow(0.84, safeLevel - 1)).round();
    final baseGravityMs = rawGravity.clamp(85, 780);

    // Spawn delay (ARE) tightens progressively: 220ms at Lv 1 -> 40ms floor.
    final rawSpawnDelay = 220 - ((safeLevel - 1) * 18);
    final spawnDelayMs = rawSpawnDelay.clamp(40, 220);

    // Lock delay tightens gracefully while preserving tactile tucking window.
    final rawLockDelay = 520 - ((safeLevel - 1) * 26);
    final lockDelayMs = rawLockDelay.clamp(240, 520);

    if (safeLevel <= 2) {
      return DifficultyProfile(
        level: safeLevel,
        tierLabel: 'KLASIK',
        tierHint: '7 Tetromino Klasik',
        baseGravityMs: baseGravityMs,
        spawnDelayMs: spawnDelayMs,
        lockDelayMs: lockDelayMs,
        extendedPieceRatio: 0.0,
        speedVariance: 0.0,
        unlockedExtendedPieces: unlockedExtended,
      );
    }

    if (safeLevel <= 4) {
      return DifficultyProfile(
        level: safeLevel,
        tierLabel: 'VARIASI',
        tierHint: 'Bentuk Baru & Tempo Dinamis',
        baseGravityMs: baseGravityMs,
        spawnDelayMs: spawnDelayMs,
        lockDelayMs: lockDelayMs,
        extendedPieceRatio: safeLevel == 3 ? 0.25 : 0.35,
        speedVariance: 0.14,
        unlockedExtendedPieces: unlockedExtended,
      );
    }

    if (safeLevel <= 6) {
      return DifficultyProfile(
        level: safeLevel,
        tierLabel: 'KOMPLEKS',
        tierHint: 'Pentomino Kompleks & Spawn Cepat',
        baseGravityMs: baseGravityMs,
        spawnDelayMs: spawnDelayMs,
        lockDelayMs: lockDelayMs,
        extendedPieceRatio: safeLevel == 5 ? 0.45 : 0.52,
        speedVariance: 0.20,
        unlockedExtendedPieces: unlockedExtended,
      );
    }

    final masterRatio =
        (0.58 + ((safeLevel - 7) * 0.03)).clamp(0.58, 0.72).toDouble();
    return DifficultyProfile(
      level: safeLevel,
      tierLabel: 'MASTER',
      tierHint: 'Variasi Penuh & Kecepatan Ekstrem',
      baseGravityMs: baseGravityMs,
      spawnDelayMs: spawnDelayMs,
      lockDelayMs: lockDelayMs,
      extendedPieceRatio: masterRatio,
      speedVariance: 0.25,
      unlockedExtendedPieces: unlockedExtended,
    );
  }
}
