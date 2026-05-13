import 'package:flutter_test/flutter_test.dart';
import '../lib/core/parsers/card_parser.dart';

void main() {
  group('CardParser Tests', () {
    test('should parse valid card text', () {
      const rawText = """
        BANK OF THE WORLD
        GOLD DEBIT
        4539 1485 4552 4310
        VALID THRU 12/25
        JOHN DOE
      """;

      final details = CardParser.parse(rawText);

      expect(details.cardNumber, '4539148545524310');
      expect(details.expiryDate, '12/25');
      expect(details.cardHolderName, 'JOHN DOE');
      expect(details.isValid, isTrue);
    });

    test('should handle OCR mistakes (O to 0, I to 1)', () {
      const rawText = """
        4539 1485 4552 431O
        EXPIRY 12/25
      """;
      // This text would be cleaned by TextCleaner first in OcrService
      // But let's see how parser handles cleaned text
      final cleanedText = rawText.replaceAll('O', '0');
      final details = CardParser.parse(cleanedText);

      expect(details.cardNumber, '4539148545524310');
      expect(details.isValid, isTrue);
    });

    test('should return invalid state for noise only', () {
      const rawText = "Random noise 1234 text without card";
      final details = CardParser.parse(rawText);
      expect(details.isValid, isFalse);
    });
  });
}
