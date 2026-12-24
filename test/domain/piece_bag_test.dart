import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:tetra/domain/engine/difficulty_scaler.dart';
import 'package:tetra/domain/engine/piece_bag.dart';
import 'package:tetra/domain/models/block_type.dart';

void main() {
  group('ProgressivePieceBag', () {
    test('Level 1 emits balanced classic 7-bags with steady speed', () {
      final bag = ProgressivePieceBag(random: math.Random(42));
      final lv1 = DifficultyScaler.forLevel(1);

      final firstSeven = List.generate(7, (_) => bag.nextPiece(lv1));
      expect(firstSeven.map((p) => p.type).toSet(), hasLength(7));
      expect(firstSeven.every((p) => p.type.isClassic), isTrue);
      expect(firstSeven.every((p) => p.speedFactor == 1.0), isTrue);
      expect(firstSeven.every((p) => !p.isFastSpawn), isTrue);
    });

    test('Level 3+ emits extended shapes and varied spawn speeds', () {
      final bag = ProgressivePieceBag(random: math.Random(7));
      final lv3 = DifficultyScaler.forLevel(3);

      final sample = List.generate(120, (_) => bag.nextPiece(lv3));
      final extendedCount = sample.where((p) => !p.type.isClassic).length;
      final distinctSpeeds = sample.map((p) => p.speedFactor).toSet();
      final fastCount = sample.where((p) => p.isFastSpawn).length;

      expect(extendedCount, greaterThan(10));
      expect(distinctSpeeds.length, greaterThan(5));
      expect(fastCount, greaterThan(0));
    });

    test('Level 7+ produces more extended shapes than Level 3 and includes master pieces', () {
      final bagLv3 = ProgressivePieceBag(random: math.Random(99));
      final bagLv7 = ProgressivePieceBag(random: math.Random(99));

      final lv3 = DifficultyScaler.forLevel(3);
      final lv7 = DifficultyScaler.forLevel(7);

      final sampleLv3 = List.generate(200, (_) => bagLv3.nextPiece(lv3));
      final sampleLv7 = List.generate(200, (_) => bagLv7.nextPiece(lv7));

      final extLv3 = sampleLv3.where((p) => !p.type.isClassic).length;
      final extLv7 = sampleLv7.where((p) => !p.type.isClassic).length;

      expect(extLv7, greaterThan(extLv3));
      expect(
        sampleLv7.map((p) => p.type).toSet(),
        containsAll(<BlockType>[BlockType.longI, BlockType.bigT]),
      );
    });
  });
}
