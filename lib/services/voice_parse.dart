/// Result of voice input parsing
class VoiceParseResult {
  final double amount;
  final String category;
  final String type; // "expense" | "income"

  VoiceParseResult({
    required this.amount,
    required this.category,
    required this.type,
  });
}

/// Simple voice input parser for Turkish and English
class VoiceParser {
  /// Parse voice input to extract amount, category, and transaction type
  /// 
  /// Example inputs:
  /// TR: "Bugün 120 TL market harcaması", "500 maaş geliri", "200 ulaşım"
  /// EN: "Today 15 usd coffee", "salary income 2000", "transport 50"
  static VoiceParseResult? parse(String input) {
    final text = input.toLowerCase().replaceAll(',', '.');

    // Extract amount (number with optional decimals)
    final numMatch = RegExp(r'(\d+(\.\d{1,2})?)').firstMatch(text);
    if (numMatch == null) return null;
    
    final amount = double.tryParse(numMatch.group(1)!) ?? 0;
    if (amount <= 0) return null;

    // Determine type (income vs expense)
    final incomeHints = [
      'gelir', 'income', 'maaş', 'salary', 'bonus', 
      'ödeme', 'payment', 'kazanç', 'earning'
    ];
    final type = incomeHints.any((w) => text.contains(w)) ? 'income' : 'expense';

    // Extract category from known keywords
    final categoryKeywords = {
      // Turkish
      'market': 'market',
      'yemek': 'food',
      'yiyecek': 'food',
      'restoran': 'food',
      'lokanta': 'food',
      'ulaşım': 'transport',
      'taksi': 'transport',
      'otobüs': 'transport',
      'metro': 'transport',
      'benzin': 'transport',
      'fatura': 'bills',
      'elektrik': 'bills',
      'su': 'bills',
      'internet': 'bills',
      'telefon': 'bills',
      'eğlence': 'entertainment',
      'sinema': 'entertainment',
      'film': 'entertainment',
      'giyim': 'shopping',
      'kıyafet': 'shopping',
      'ayakkabı': 'shopping',
      'sağlık': 'health',
      'hastane': 'health',
      'doktor': 'health',
      'ilaç': 'health',
      // English
      'coffee': 'food',
      'restaurant': 'food',
      'dining': 'food',
      'groceries': 'food',
      'transport': 'transport',
      'taxi': 'transport',
      'uber': 'transport',
      'bus': 'transport',
      'gas': 'transport',
      'fuel': 'transport',
      'rent': 'bills',
      'utilities': 'bills',
      'electricity': 'bills',
      'water': 'bills',
      'internet': 'bills',
      'phone': 'bills',
      'entertainment': 'entertainment',
      'movie': 'entertainment',
      'cinema': 'entertainment',
      'shopping': 'shopping',
      'clothes': 'shopping',
      'clothing': 'shopping',
      'health': 'health',
      'doctor': 'health',
      'medicine': 'health',
      'hospital': 'health',
    };

    String category = 'other';
    for (final entry in categoryKeywords.entries) {
      if (text.contains(entry.key)) {
        category = entry.value;
        break;
      }
    }

    return VoiceParseResult(
      amount: amount,
      category: category,
      type: type,
    );
  }

  /// Get suggested category name in current locale
  static String getCategoryDisplay(String category, String locale) {
    final categoryNames = {
      'tr': {
        'food': 'Yiyecek & İçecek',
        'transport': 'Ulaşım',
        'bills': 'Faturalar',
        'entertainment': 'Eğlence',
        'shopping': 'Alışveriş',
        'health': 'Sağlık',
        'market': 'Market',
        'other': 'Diğer',
      },
      'en': {
        'food': 'Food & Drink',
        'transport': 'Transport',
        'bills': 'Bills',
        'entertainment': 'Entertainment',
        'shopping': 'Shopping',
        'health': 'Health',
        'market': 'Groceries',
        'other': 'Other',
      },
    };

    return categoryNames[locale]?[category] ?? category;
  }
}

