import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../core/utils/text_cleaner.dart';

class OcrService {
  final TextRecognizer _textRecognizer = TextRecognizer();

  /// Recognizes text from a file image.
  Future<String> recognizeTextFromImage(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      String rawText = recognizedText.text;
      return rawText;
    } catch (e) {
      rethrow;
    }
  }

  /// Disposes resources.
  void dispose() {
    _textRecognizer.close();
  }
}
