// Receipt scanner platform seam and stub implementation.

library;

import '../models/ocr_line.dart';

/// Turns an image file into recognized text lines.
abstract class ReceiptScanner {
  Future<List<OcrLine>> scan(String imagePath);
}

/// Desktop/test stub keeps the full pipeline testable during development.
class StubReceiptScanner implements ReceiptScanner {
  @override
  Future<List<OcrLine>> scan(String imagePath) async => const [
    OcrLine(text: 'Cheeseburger', top: 60, bottom: 78, left: 20),
    OcrLine(text: '8.95', top: 61, bottom: 79, left: 300),
    OcrLine(text: 'Fries', top: 90, bottom: 108, left: 20),
    OcrLine(text: '3.50', top: 91, bottom: 109, left: 300),
    OcrLine(text: 'Milkshake', top: 120, bottom: 138, left: 20),
    OcrLine(text: '4.25', top: 122, bottom: 140, left: 300),
    OcrLine(text: 'TOTAL', top: 170, bottom: 188, left: 20),
    OcrLine(text: '16.70', top: 170, bottom: 188, left: 300),
  ];
}
