import 'package:flutter_test/flutter_test.dart';
import '../lib/core/parsers/luhn_validator.dart';

void main() {
  group('LuhnValidator Tests', () {
    test('should return true for valid Visa card', () {
      // Common test card number
      expect(LuhnValidator.isValid('4539148545524310'), isTrue);
    });

    test('should return true for valid Mastercard', () {
      expect(LuhnValidator.isValid('5105105105105100'), isTrue);
    });

    test('should return false for invalid card number', () {
      expect(LuhnValidator.isValid('4539148545524311'), isFalse);
    });

    test('should handle spaces and dashes', () {
      expect(LuhnValidator.isValid('4539-1485-4552-4310'), isTrue);
      expect(LuhnValidator.isValid('4539 1485 4552 4310'), isTrue);
    });

    test('should return false for too short numbers', () {
      expect(LuhnValidator.isValid('12345'), isFalse);
    });
  });
}
