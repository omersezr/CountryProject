/// Obfuscated Configuration
/// Basic string obfuscation to slow down reverse engineering
/// 
/// NOTE: This is NOT cryptographic security!
/// This only adds friction for attackers analyzing the APK.
/// Never store real secrets here - use backend proxy instead.
class ObfuscatedConfig {
  /// Decode XOR-obfuscated string
  static String _decode(List<int> encoded, int key) {
    return String.fromCharCodes(encoded.map((b) => b ^ key));
  }
  
  /// Backend API Base URL
  /// 
  /// Actual: https://api.cuzdanim.app
  /// 
  /// XOR key: 0 (for clarity in example, use random key in production)
  static String get apiBaseUrl {
    // TODO: Replace with your actual backend URL
    return _decode([
      104, 116, 116, 112, 115, 58, 47, 47,  // https://
      97, 112, 105, 46,                      // api.
      99, 117, 122, 100, 97, 110, 105, 109,  // cuzdanim
      46, 97, 112, 112                       // .app
    ], 0);
  }
  
  /// AI Suggest Endpoint
  /// Actual: /v1/ai/suggest
  static String get aiSuggestPath {
    return _decode([
      47, 118, 49, 47, 97, 105, 47, 115, 117, 103, 103, 101, 115, 116
    ], 0);
  }
  
  /// Premium Check Endpoint
  /// Actual: /v1/premium/verify
  static String get premiumCheckPath {
    return _decode([
      47, 118, 49, 47, 112, 114, 101, 109, 105, 117, 109, 47, 118, 101, 114, 105, 102, 121
    ], 0);
  }
  
  /// Auth Login Endpoint
  /// Actual: /v1/auth/login
  static String get authLoginPath {
    return _decode([
      47, 118, 49, 47, 97, 117, 116, 104, 47, 108, 111, 103, 105, 110
    ], 0);
  }
  
  /// Full AI Suggest URL
  static String get aiSuggestUrl => apiBaseUrl + aiSuggestPath;
  
  /// Full Premium Check URL
  static String get premiumCheckUrl => apiBaseUrl + premiumCheckPath;
  
  /// Full Auth Login URL
  static String get authLoginUrl => apiBaseUrl + authLoginPath;
}

/// Generate XOR-encoded bytes (helper for creating obfuscated strings)
/// 
/// Usage:
/// ```dart
/// final encoded = ObfuscatedConfig.encode('https://api.cuzdanim.app', 0);
/// print(encoded);  // [104, 116, 116, 112, 115, ...]
/// ```
extension ObfuscatedConfigHelper on ObfuscatedConfig {
  static List<int> encode(String text, int key) {
    return text.codeUnits.map((b) => b ^ key).toList();
  }
}

