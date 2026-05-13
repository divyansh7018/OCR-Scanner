import '../models/bank_details.dart';
import '../utils/text_cleaner.dart';

class PassbookParser {
  /// Parses raw text from bank documents into BankDetails.
  static BankDetails parse(String rawText) {
    final lines = rawText.split('\n');
    String? accountNumber;
    String? ifscCode;
    String? holderName;

    // Use corrected text for numeric fields
    final correctedText = TextCleaner.cleanForDigits(rawText);

    // 1. Extract IFSC Code (Format: 4 letters, 5th char is 0, then 6 characters)
    // Note: cleanForDigits handles O -> 0, which is vital for IFSC
    final ifscLabelRegex = RegExp(r'(?i)(?:ifsc|ifsc\s+code|code):?\s*([A-Z]{4}0[A-Z0-9]{6})\b');
    final ifscMatchLabel = ifscLabelRegex.firstMatch(correctedText.toUpperCase());
    
    if (ifscMatchLabel != null) {
      ifscCode = ifscMatchLabel.group(1);
    } else {
      final standaloneIfscRegex = RegExp(r'\b[A-Z]{4}0[A-Z0-9]{6}\b');
      final standaloneMatch = standaloneIfscRegex.firstMatch(correctedText.toUpperCase());
      ifscCode = standaloneMatch?.group(0);
    }

    // 2. Extract Account Number
    // Handle variations: Account No, A/c No, Acc No, Account Number
    final accRegex = RegExp(r'(?i)(?:account|acc|a/c|acct|acc\.?|a/c\.?)\s*(?:no|number|num)?[:.\s\-]*(\d{9,18})');
    final accMatch = accRegex.firstMatch(correctedText);
    if (accMatch != null) {
      accountNumber = accMatch.group(1);
    } else {
      // fallback: find the longest digit sequence that isn't phone or ifsc part
      final allDigitGroups = RegExp(r'\d{9,20}').allMatches(correctedText);
      for (final match in allDigitGroups) {
        final val = match.group(0)!;
        if (ifscCode != null && ifscCode.contains(val)) continue;
        accountNumber = val;
        break;
      }
    }

    // 3. Extract Holder Name
    final titles = ['mr', 'mrs', 'ms', 'miss', 'dr', 'shri', 'smt'];
    final excludeKeywords = ['ifsc', 'branch', 'bank', 'limited', 'statement', 'address', 'phone', 'date', 'nominee'];
    
    for (final line in lines) {
      final cleanLine = line.trim();
      final lowerLine = cleanLine.toLowerCase();

      // Check for explicit "Name: ...."
      final explicitNameRegex = RegExp(r'(?i)(?:name|account holder|customer name|holder|beneficiary):?[\s]*([A-Z.\s]{3,})');
      final explicitMatch = explicitNameRegex.firstMatch(cleanLine);
      
      String? potential;
      if (explicitMatch != null) {
        potential = explicitMatch.group(1)?.trim();
      } else if (cleanLine.length > 5 && 
                 cleanLine.length < 40 &&
                 !RegExp(r'\d').hasMatch(cleanLine) && 
                 !excludeKeywords.any((kw) => lowerLine.contains(kw))) {
        
        // If it starts with a title or is all uppercase
        if (titles.any((t) => lowerLine.startsWith('$t ')) || 
            titles.any((t) => lowerLine.startsWith('$t.')) ||
            cleanLine == cleanLine.toUpperCase()) {
          potential = cleanLine;
        }
      }

      if (potential != null) {
        // Strip titles
        String finalName = potential;
        for (final title in titles) {
          final tRegex = RegExp('^$title[.\\s]+', caseSensitive: false);
          if (tRegex.hasMatch(finalName)) {
            finalName = finalName.replaceFirst(tRegex, '').trim();
          }
        }
        
        // Final sanity check on name
        if (finalName.length > 3 && !excludeKeywords.any((kw) => finalName.toLowerCase().contains(kw))) {
          holderName = finalName;
          break;
        }
      }
    }

    return BankDetails(
      accountHolderName: holderName ?? 'Not Detected',
      accountNumber: accountNumber ?? 'Not Detected',
      ifscCode: ifscCode ?? 'Not Detected',
    );
  }
}
