import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/models/card_details.dart';
import '../../core/parsers/card_parser.dart';
import '../../services/ocr_service.dart';

import '../../shared/models/scanner_state.dart';
export '../../shared/models/scanner_state.dart';

class CardController extends ChangeNotifier {
  final OcrService _ocrService = OcrService();
  final ImagePicker _picker = ImagePicker();

  CardDetails? _details;
  String? _imagePath;
  ScannerState _state = ScannerState.idle;
  String? _errorMessage;
  bool _isCardNumberVisible = false;

  CardDetails? get details => _details;
  String? get imagePath => _imagePath;
  ScannerState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get isCardNumberVisible => _isCardNumberVisible;

  void toggleCardNumberVisibility() {
    _isCardNumberVisible = !_isCardNumberVisible;
    notifyListeners();
  }

  Future<void> scanCard(ImageSource source) async {
    _state = ScannerState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image == null) {
        _state = ScannerState.idle;
        notifyListeners();
        return;
      }

      _imagePath = image.path;
      final rawText = await _ocrService.recognizeTextFromImage(image.path);
      
      final parsed = CardParser.parse(rawText);
      
      if (parsed.isValid) {
        _details = parsed;
        _state = ScannerState.success;
      } else {
        _errorMessage = "Could not detect a valid card number. Please try again with a clearer image.";
        _state = ScannerState.error;
      }
    } catch (e) {
      _errorMessage = "OCR Processing failed: $e";
      _state = ScannerState.error;
    } finally {
      notifyListeners();
    }
  }

  void reset() {
    _details = null;
    _imagePath = null;
    _state = ScannerState.idle;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }
}
