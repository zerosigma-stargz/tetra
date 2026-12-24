/// Indonesian-style numeric formatting matching DESIGN.md (`14.850`, `08.420`, `07`).
class ScoreFormatter {
  const ScoreFormatter._();

  static String formatScore(int score, {int minDigits = 0}) {
    final safe = score < 0 ? 0 : score;
    var digits = safe.toString();
    if (minDigits > 0 && digits.length < minDigits) {
      digits = digits.padLeft(minDigits, '0');
    }

    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static String formatTwoDigits(int value) {
    final safe = value < 0 ? 0 : value;
    return safe.toString().padLeft(2, '0');
  }
}
