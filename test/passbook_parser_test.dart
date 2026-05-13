import 'package:flutter_test/flutter_test.dart';
import '../lib/core/parsers/passbook_parser.dart';

void main() {
  group('PassbookParser Tests', () {
    test('should parse bank document text', () {
      const rawText = """
        STATE BANK OF INDIA
        BRANCH: MUMBAI MAIN
        IFSC CODE: SBIN0001234
        A/C NO: 12345678901
        NAME: RAJESH KUMAR
      """;

      final details = PassbookParser.parse(rawText);

      expect(details.ifscCode, 'SBIN0001234');
      expect(details.accountNumber, '12345678901');
      expect(details.accountHolderName, contains('RAJESH KUMAR'));
    });

    test('should handle noisy bank text', () {
      const rawText = """
        Random transaction info
        IFSC: SBIN0009999
        Ac No 987654321000
        Customer Name - ANITA SHARMA
      """;

      final details = PassbookParser.parse(rawText);

      expect(details.ifscCode, 'SBIN0009999');
      expect(details.accountNumber, '987654321000');
      expect(details.accountHolderName, 'ANITA SHARMA');
    });
  });
}
