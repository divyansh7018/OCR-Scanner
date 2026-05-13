import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/models/bank_details.dart';
import '../../core/parsers/passbook_parser.dart';
import '../../services/ocr_service.dart';
import '../../shared/models/scanner_state.dart';

class PassbookController extends ChangeNotifier {
  final OcrService _ocrService = OcrService();
  final ImagePicker _picker = ImagePicker();

  BankDetails? _details;
  String? _imagePath;
  ScannerState _state = ScannerState.idle;
  String? _errorMessage;
  bool _isAccountNumberVisible = false;

  BankDetails? get details => _details;
  String? get imagePath => _imagePath;
  ScannerState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get isAccountNumberVisible => _isAccountNumberVisible;

  void toggleAccountNumberVisibility() {
    _isAccountNumberVisible = !_isAccountNumberVisible;
    notifyListeners();
  }

  Future<void> scanPassbook(ImageSource source) async {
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
      
      _details = PassbookParser.parse(rawText);
      _state = ScannerState.success;
    } catch (e) {
      _errorMessage = "Processing failed: $e";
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
