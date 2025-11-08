import 'dart:convert';
import 'package:http/http.dart' as http;

/// Currency exchange rate service
/// Uses free API for real-time exchange rates
class CurrencyService {
  // Using exchangerate-api.com (free tier: 1,500 requests/month)
  static const String _baseUrl = 'https://api.exchangerate-api.com/v4/latest';
  
  // Cache for rates (valid for 1 hour)
  static DateTime? _lastFetch;
  static Map<String, double>? _cachedRates;
  
  /// Get exchange rates for base currency
  /// TODO: Add API key for production use
  static Future<Map<String, double>> getExchangeRates({
    String baseCurrency = 'TRY',
    bool forceRefresh = false,
  }) async {
    // Return cached rates if fresh (< 1 hour old)
    if (!forceRefresh && 
        _cachedRates != null && 
        _lastFetch != null && 
        DateTime.now().difference(_lastFetch!).inHours < 1) {
      return _cachedRates!;
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/$baseCurrency'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rates = Map<String, double>.from(
          (data['rates'] as Map).map((k, v) => MapEntry(k, v.toDouble())),
        );
        
        _cachedRates = rates;
        _lastFetch = DateTime.now();
        
        return rates;
      } else {
        throw Exception('Failed to fetch exchange rates: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching exchange rates: $e');
      // Return cached rates if available, even if expired
      if (_cachedRates != null) {
        return _cachedRates!;
      }
      // Return default rates as fallback
      return _getDefaultRates(baseCurrency);
    }
  }

  /// Convert amount from one currency to another
  static Future<double> convert({
    required double amount,
    required String from,
    required String to,
  }) async {
    if (from == to) return amount;

    final rates = await getExchangeRates(baseCurrency: from);
    final rate = rates[to];
    
    if (rate == null) {
      throw Exception('Exchange rate not found for $from -> $to');
    }

    return amount * rate;
  }

  /// Get popular crypto prices in TRY
  /// TODO: Integrate with CoinGecko or Binance API
  static Future<Map<String, double>> getCryptoPrices() async {
    // Stub implementation - returns mock data
    // TODO: Replace with real API call
    try {
      // Using CoinGecko free API
      final response = await http.get(
        Uri.parse('https://api.coingecko.com/api/v3/simple/price?ids=bitcoin,ethereum,tether&vs_currencies=try'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'BTC': (data['bitcoin']?['try'] as num?)?.toDouble() ?? 0,
          'ETH': (data['ethereum']?['try'] as num?)?.toDouble() ?? 0,
          'USDT': (data['tether']?['try'] as num?)?.toDouble() ?? 0,
        };
      }
    } catch (e) {
      print('Error fetching crypto prices: $e');
    }

    // Fallback mock data
    return {
      'BTC': 2500000.0,
      'ETH': 150000.0,
      'USDT': 32.5,
    };
  }

  /// Get gold price in TRY (per gram)
  /// TODO: Integrate with real gold price API
  static Future<double> getGoldPrice() async {
    // Stub implementation
    // TODO: Use a real API like goldapi.io or investing.com
    try {
      // Mock implementation - in production use actual API
      // Example: https://www.goldapi.io/api/XAU/TRY
      return 2150.0; // TRY per gram
    } catch (e) {
      print('Error fetching gold price: $e');
      return 2150.0;
    }
  }

  /// Get default exchange rates (fallback)
  static Map<String, double> _getDefaultRates(String baseCurrency) {
    // Approximate rates as of Nov 2024
    final defaultRates = {
      'TRY': {
        'USD': 0.029,
        'EUR': 0.027,
        'GBP': 0.023,
        'TRY': 1.0,
      },
      'USD': {
        'TRY': 34.5,
        'EUR': 0.92,
        'GBP': 0.79,
        'USD': 1.0,
      },
      'EUR': {
        'TRY': 37.5,
        'USD': 1.09,
        'GBP': 0.86,
        'EUR': 1.0,
      },
    };

    return Map<String, double>.from(
      defaultRates[baseCurrency] ?? {'TRY': 1.0},
    );
  }

  /// Format currency with symbol
  static String formatCurrency(double amount, String currency) {
    final symbols = {
      'TRY': '₺',
      'USD': '\$',
      'EUR': '€',
      'GBP': '£',
      'BTC': '₿',
      'ETH': 'Ξ',
    };

    final symbol = symbols[currency] ?? currency;
    return '$symbol${amount.toStringAsFixed(2)}';
  }
}

