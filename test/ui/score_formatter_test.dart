import 'package:test/test.dart';
import 'package:tetra/ui/core/utils/score_formatter.dart';

void main() {
  group('ScoreFormatter', () {
    test('formats scores using Indonesian dot thousands separators', () {
      expect(ScoreFormatter.formatScore(0), '0');
      expect(ScoreFormatter.formatScore(800), '800');
      expect(ScoreFormatter.formatScore(1500), '1.500');
      expect(ScoreFormatter.formatScore(14850), '14.850');
      expect(ScoreFormatter.formatScore(1234567), '1.234.567');
    });

    test('supports zero-padded HUD scores and two-digit counters', () {
      expect(ScoreFormatter.formatScore(0, minDigits: 5), '00.000');
      expect(ScoreFormatter.formatScore(8420, minDigits: 5), '08.420');
      expect(ScoreFormatter.formatScore(16240, minDigits: 5), '16.240');
      expect(ScoreFormatter.formatTwoDigits(4), '04');
      expect(ScoreFormatter.formatTwoDigits(12), '12');
    });
  });
}
