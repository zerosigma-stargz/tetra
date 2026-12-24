import 'package:test/test.dart';
import 'package:tetra/domain/engine/difficulty_scaler.dart';
import 'package:tetra/domain/models/block_type.dart';

void main() {
  group('DifficultyScaler', () {
    test('advances level every 8 cleared lines', () {
      expect(DifficultyScaler.levelForLines(0), 1);
      expect(DifficultyScaler.levelForLines(7), 1);
      expect(DifficultyScaler.levelForLines(8), 2);
      expect(DifficultyScaler.levelForLines(15), 2);
      expect(DifficultyScaler.levelForLines(16), 3);
      expect(DifficultyScaler.levelForLines(48), 7);
    });

    test('progressively increases gravity speed and tightens spawn/lock delays', () {
      var prev = DifficultyScaler.forLevel(1);
      for (var lv = 2; lv <= 15; lv++) {
        final curr = DifficultyScaler.forLevel(lv);
        expect(curr.baseGravityMs, lessThanOrEqualTo(prev.baseGravityMs));
        expect(curr.spawnDelayMs, lessThanOrEqualTo(prev.spawnDelayMs));
        expect(curr.lockDelayMs, lessThanOrEqualTo(prev.lockDelayMs));
        prev = curr;
      }

      final lv1 = DifficultyScaler.forLevel(1);
      final lv12 = DifficultyScaler.forLevel(12);
      expect(lv12.baseGravityMs, lessThan(lv1.baseGravityMs ~/ 3));
      expect(lv12.spawnDelayMs, lessThan(lv1.spawnDelayMs ~/ 3));
    });

    test('unlocks richer shape tiers and dynamic spawn speed progressively', () {
      final lv1 = DifficultyScaler.forLevel(1);
      expect(lv1.tierLabel, 'KLASIK');
      expect(lv1.hasExtendedShapes, isFalse);
      expect(lv1.hasDynamicSpawnSpeed, isFalse);

      final lv3 = DifficultyScaler.forLevel(3);
      expect(lv3.tierLabel, 'VARIASI');
      expect(lv3.hasExtendedShapes, isTrue);
      expect(lv3.hasDynamicSpawnSpeed, isTrue);
      expect(
        lv3.unlockedExtendedPieces,
        containsAll(<BlockType>[BlockType.miniL, BlockType.uCup]),
      );

      final lv5 = DifficultyScaler.forLevel(5);
      expect(lv5.tierLabel, 'KOMPLEKS');
      expect(lv5.extendedPieceRatio, greaterThan(lv3.extendedPieceRatio));
      expect(lv5.speedVariance, greaterThan(lv3.speedVariance));
      expect(
        lv5.unlockedExtendedPieces,
        containsAll(<BlockType>[BlockType.plus, BlockType.wStairs]),
      );

      final lv7 = DifficultyScaler.forLevel(7);
      expect(lv7.tierLabel, 'MASTER');
      expect(lv7.extendedPieceRatio, greaterThan(lv5.extendedPieceRatio));
      expect(lv7.speedVariance, greaterThan(lv5.speedVariance));
      expect(
        lv7.unlockedExtendedPieces,
        containsAll(<BlockType>[BlockType.longI, BlockType.bigT]),
      );
    });
  });
}
