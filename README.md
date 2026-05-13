# OCR Scanner App 🚀

A production-quality Flutter application designed for high-precision OCR scanning and manual parsing of Credit Cards and Bank Passbooks.

## 📱 Features

- **Card Scanner Module**: 
  - Real-time camera or gallery input.
  - Automatic extraction of **Card Number**, **Expiry Date**, and **Card Holder Name**.
  - **Luhn Algorithm** validation for card numbers.
  - Intelligent masking: `XXXX XXXX XXXX 1234`.
  - Detection of card types (Visa, Mastercard, RuPay, Amex).
- **Passbook Scanner Module**:
  - Scans bank documents, passbooks, and cheque leaves.
  - Extracts **Account Holder Name**, **Account Number**, and **IFSC Code**.
  - Robust regex-based matching for varied banking formats.
- **On-Device Processing**: 
  - Total privacy and speed. No cloud services used for parsing.
  - OCR powered by ML Kit (on-device).

## 🛠 Libraries Used

- **`google_mlkit_text_recognition`**: High-speed local OCR.
- **`camera`**: Direct device hardware access.
- **`image_picker`**: Seamless gallery integration.
- **`provider`**: Lightweight and scalable state management.
- **`lucide_icons`**: Clean, modern iconography.
- **`google_fonts`**: Professional typography (Inter).

## 📂 Folder Structure

```text
lib/
├── core/
│   ├── parsers/        # Manual parsing logic (Card, Passbook)
│   ├── models/         # Data models for extracted entities
│   ├── utils/          # Text cleaning and regex utilities
├── services/           # OCR service wrapper for ML Kit
├── features/
│   ├── home/           # Main landing navigation
│   ├── card_scanner/   # Card scanning feature (UI + Logic)
│   ├── passbook_scanner/# Bank scanning feature (UI + Logic)
├── shared/             # Theme and global widgets
└── main.dart           # App entry point
```

## 🧠 How It Works

### 1. OCR (Optical Character Recognition)
We use Google ML Kit's Text Recognition to convert image pixels into raw text. The `OcrService` handles image loading and initial cleaning of common OCR misreads (e.g., mistaking `O` for `0` or `I` for `1`).

### 2. Manual Parsing Logic
Instead of relying on unstable external libraries for domain-specific parsing, we implemented custom robust logic:

- **Card Parser**:
  - Scans for digit sequences of 13-19 characters.
  - Validates every candidate against the **Luhn Algorithm**.
  - Uses Regex to identify date patterns (MM/YY, MM-YY).
  - Uses heuristics to identify the Name (usually uppercase lines without numbers).
- **Passbook Parser**:
  - Uses specific Regex for IFSC codes (`[A-Z]{4}0[A-Z0-9]{6}`).
  - Identifies account numbers using keyword proximity (e.g., "A/c", "Account No").
  - Extracts names via proximity and capitalized line patterns.

### 3. Luhn Algorithm
The card validator implements the Luhn check manually:
- Double every second digit from the right.
- If doubling results in a number > 9, subtract 9.
- Sum all digits and check if the total is divisible by 10.

## 🧪 Testing

Comprehensive unit tests are included in the `test/` directory.

To run tests:
```bash
flutter test
```

Tested scenarios:
- Valid/Invalid Luhn sequences.
- Noisy OCR text parsing.
- Card type detection.
- Bank document pattern matching.

## 🚀 Setup Instructions

1. **Prerequisites**: Ensure Flutter SDK (>= 3.0.0) is installed.
2. **Clone/Download**: Download the project source.
3. **Install Dependencies**:
   ```bash
   flutter pub get
   ```
4. **Run the App**:
   ```bash
   flutter run
   ```

## 🛡 Assumptions & Limitations

- **Image Quality**: OCR accuracy is highly dependent on lighting and focus.
- **Language**: Current parsers are optimized for English characters and Indian Banking formats (IFSC).
- **Camera Access**: The app requires camera permissions to function correctly.
- **Privacy**: All data is processed locally; no data ever leaves the device.

## 🔮 Future Improvements

- [ ] Scan history with local database (Sqflite).
- [ ] Export as CSV/JSON.
- [ ] Support for multiple languages.
- [ ] Flash toggle for better night scanning.
- [ ] Auto-capture detection when card is in frame.
