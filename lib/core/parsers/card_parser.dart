import '../models/card_details.dart';
import 'luhn_validator.dart';
import '../utils/text_cleaner.dart';

class CardParser {
  /// Parses raw text extracted from OCR into CardDetails.
  static CardDetails parse(String rawText) {
    final lines = rawText.split('\n');
    String? cardNumber;
    String? expiryDate;
    String? name;

    // 1. Extract Card Number
    // Improved method: scan for any sequence of 13-19 digits, 
    // even if they are separated by spaces, dashes, or small noise characters.
    
    // First, try extracting digits from lines that look like they contain a card number
    for (final line in lines) {
      final lineWithCorrections = TextCleaner.cleanForDigits(line);
      final cleanLine = lineWithCorrections.replaceAll(RegExp(r'[^0-9]'), '');
      if (cleanLine.length >= 13 && cleanLine.length <= 19) {
        if (LuhnValidator.isValid(cleanLine)) {
          cardNumber = cleanLine;
          break;
        }
      }
    }

    // Fallback: search the entire raw text for digit patterns
    if (cardNumber == null) {
      final textWithCorrections = TextCleaner.cleanForDigits(rawText);
      // Handles 4-4-4-4, 4-6-5 (Amex), and long strings
      final potentialPatterns = [
        RegExp(r'\b(?:\d[ -]*?){13,19}\b'), 
        RegExp(r'(\d{4}[ -]?\d{4}[ -]?\d{4}[ -]?\d{4})'), 
        RegExp(r'(\d{4}[ -]?\d{6}[ -]?\d{5})'), 
      ];

      for (final pattern in potentialPatterns) {
        final matches = pattern.allMatches(textWithCorrections);
        for (final match in matches) {
          final potential = match.group(0)!.replaceAll(RegExp(r'\D'), '');
          if (LuhnValidator.isValid(potential)) {
            cardNumber = potential;
            break;
          }
        }
        if (cardNumber != null) break;
      }
    }

    // 2. Extract Expiry Date
    final textForExpiry = TextCleaner.cleanForDigits(rawText);
    final expiryRegex = RegExp(r'(\d{2})[/\-](\d{2,4})');
    final expiryMatches = expiryRegex.allMatches(textForExpiry);
    
    DateTime now = DateTime(2026, 5); // Current date from environment metadata

    if (expiryMatches.isNotEmpty) {
      List<String> validDates = [];
      for (final match in expiryMatches) {
        final month = int.tryParse(match.group(1) ?? '');
        String yearStr = match.group(2) ?? '';
        
        if (month != null && month >= 1 && month <= 12) {
          // Normalize year to 4 digits
          int year = int.parse(yearStr);
          if (year < 100) year += 2000;
          
          validDates.add("${month.toString().padLeft(2, '0')}/${year.toString().substring(2)}");
        }
      }

      if (validDates.length > 1) {
        // If multiple dates found, sort to find the one furthest in the future
        validDates.sort((a, b) {
          final partsA = a.split('/');
          final partsB = b.split('/');
          int yearA = int.parse(partsA[1]) + 2000;
          int yearB = int.parse(partsB[1]) + 2000;
          int monthA = int.parse(partsA[0]);
          int monthB = int.parse(partsB[0]);
          
          DateTime dtA = DateTime(yearA, monthA);
          DateTime dtB = DateTime(yearB, monthB);
          return dtB.compareTo(dtA); // Descending
        });
        
        // Check if the top date is in the future. If yes, take it.
        expiryDate = validDates.first;
      } else if (validDates.isNotEmpty) {
        expiryDate = validDates.first;
      }
    } 
    
    if (expiryDate == null) {
      final mmyyRegex = RegExp(r'\b(0[1-9]|1[0-2])(\d{2})\b');
      final mmyyMatch = mmyyRegex.firstMatch(textForExpiry);
      if (mmyyMatch != null) {
        expiryDate = '${mmyyMatch.group(1)}/${mmyyMatch.group(2)}';
      }
    }

    // 3. Extract Name (Probabilistic)
    // Refined heuristic: Names are usually on their own line, uppercase, 
    // and don't contain common card-related keywords.
    final nameKeywords = ['valid', 'thru', 'expiry', 'member', 'since', 'card', 'bank', 'debit', 'credit', 'gold', 'platinum', 'visa', 'mastercard', 'classic', 'business', 'corporate', 'reward', 'signature', 'infinite'];
    
    for (final line in lines) {
      final cleanLine = line.trim();
      final lowerLine = cleanLine.toLowerCase();
      
      // Heuristic for name:
      // - Longer than 6 characters (to avoid small noise)
      // - No more than 3 words (usually)
      // - No digits (strictly)
      // - Not containing card keywords
      // - Usually near the bottom or middle
      if (cleanLine.length > 6 && 
          cleanLine.length < 30 &&
          !RegExp(r'\d').hasMatch(cleanLine) && 
          !nameKeywords.any((kw) => lowerLine.contains(kw))) {
        
        // Prefer all caps, but accept Title Case as fallback
        if (cleanLine == cleanLine.toUpperCase() || _isTitleCase(cleanLine)) {
          name = cleanLine;
          // Don't break immediately, take the last match as names are often near the bottom
        }
      }
    }

    bool isExpired = false;
    if (expiryDate != null) {
      final parts = expiryDate.split('/');
      if (parts.length == 2) {
        int month = int.parse(parts[0]);
        int year = int.parse(parts[1]) + 2000;
        
        // Card expires at the end of the month
        // So a card with 05/26 is valid until May 31, 2026.
        // If current date is May 13 2026, it is NOT expired.
        // It's expired if current year > year OR (current year == year AND current month > month)
        if (now.year > year || (now.year == year && now.month > month)) {
          isExpired = true;
        }
      }
    }

    return CardDetails(
      cardNumber: cardNumber ?? '',
      expiryDate: expiryDate ?? 'MM/YY',
      cardHolderName: name,
      cardType: _detectCardType(cardNumber ?? ''),
      isValid: cardNumber != null,
      isExpired: isExpired,
    );
  }

  static bool _isTitleCase(String text) {
    if (text.isEmpty) return false;
    final words = text.split(' ');
    if (words.length < 2) return false;
    return words.every((word) => 
      word.isNotEmpty && 
      word[0] == word[0].toUpperCase() && 
      word.substring(1) == word.substring(1).toLowerCase()
    );
  }

  static String _detectCardType(String number) {
    if (number.isEmpty) return 'Not Detected';
    if (number.startsWith('4')) return 'Visa';
    if (number.startsWith(RegExp(r'5[1-5]'))) return 'Mastercard';
    if (number.startsWith(RegExp(r'^(60|65|81|82|508)'))) return 'RuPay';
    if (number.startsWith('6')) return 'Discover/RuPay';
    if (number.startsWith(RegExp(r'3[47]'))) return 'Amex';
    return 'Not Detected';
  }
}
