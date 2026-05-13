class TextCleaner {
  /// Cleans raw OCR text for numeric fields by handling common OCR mistakes.
  static String cleanForDigits(String text) {
    return text
        .replaceAll('O', '0')
        .replaceAll('o', '0')
        .replaceAll('I', '1')
        .replaceAll('i', '1')
        .replaceAll('l', '1')
        .replaceAll('|', '1')
        .replaceAll('S', '5')
        .replaceAll('s', '5')
        .replaceAll('B', '8')
        .replaceAll('G', '6')
        .replaceAll('Z', '2');
  }

  /// Removes all non-alphanumeric characters except spaces
  static String removeNoise(String text) {
    return text.replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), '');
  }

  /// Normalizes spaces and trims
  static String normalize(String text) {
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
