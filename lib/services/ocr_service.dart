import 'dart:io';

/// OCR Service for receipt scanning
/// TODO: Integrate with Google ML Kit or Tesseract OCR
class OcrService {
  /// Extract transaction data from receipt image
  /// Returns: {amount, merchant, date, category_hint}
  /// 
  /// TODO: Implement actual OCR using:
  /// - Google ML Kit Text Recognition
  /// - Tesseract OCR
  /// - Azure Computer Vision API
  static Future<Map<String, dynamic>?> scanReceipt(File imageFile) async {
    // Stub implementation
    // TODO: Process image with OCR
    
    try {
      // In production, use ML Kit:
      // final inputImage = InputImage.fromFile(imageFile);
      // final textRecognizer = TextRecognizer();
      // final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      
      // For now, return mock data
      await Future.delayed(const Duration(seconds: 2)); // Simulate processing
      
      return {
        'amount': 125.50,
        'merchant': 'Migros',
        'date': DateTime.now(),
        'category_hint': 'market',
        'items': ['Süt', 'Ekmek', 'Peynir'],
        'confidence': 0.85,
      };
    } catch (e) {
      print('OCR Error: $e');
      return null;
    }
  }

  /// Extract numbers from text (for amount detection)
  static List<double> extractNumbers(String text) {
    final numberPattern = RegExp(r'(\d+[.,]\d{2})');
    final matches = numberPattern.allMatches(text);
    
    return matches.map((m) {
      final numStr = m.group(1)!.replaceAll(',', '.');
      return double.tryParse(numStr) ?? 0;
    }).where((n) => n > 0).toList();
  }

  /// Detect merchant/store name from text
  static String? detectMerchant(String text) {
    // Common Turkish stores/merchants
    final merchants = [
      'migros', 'a101', 'bim', 'şok', 'carrefour', 'metro',
      'starbucks', "mcdonald's", 'burger king', 'domino',
    ];
    
    final textLower = text.toLowerCase();
    
    for (var merchant in merchants) {
      if (textLower.contains(merchant)) {
        return merchant.toUpperCase();
      }
    }
    
    return null;
  }

  /// Suggest category based on merchant
  static String? suggestCategory(String? merchant) {
    if (merchant == null) return null;
    
    final merchantLower = merchant.toLowerCase();
    
    if (['migros', 'a101', 'bim', 'şok', 'carrefour'].contains(merchantLower)) {
      return 'market';
    } else if (['starbucks', 'mcdonald', 'burger', 'domino'].contains(merchantLower)) {
      return 'dining';
    } else if (['shell', 'opet', 'bp', 'petrol'].contains(merchantLower)) {
      return 'transport';
    }
    
    return null;
  }
}

/// Receipt scan result model
class ReceiptScanResult {
  final double? amount;
  final String? merchant;
  final DateTime? date;
  final String? categoryHint;
  final List<String>? items;
  final double confidence;

  ReceiptScanResult({
    this.amount,
    this.merchant,
    this.date,
    this.categoryHint,
    this.items,
    this.confidence = 0.0,
  });

  bool get isValid => amount != null && amount! > 0;
}

