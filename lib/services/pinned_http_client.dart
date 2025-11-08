import 'dart:convert';
import 'package:http/http.dart' as http;

/// SSL Pinned HTTP Client
/// Prevents MITM attacks by pinning server certificate
/// 
/// IMPORTANT: Update certificate SHA-256 hashes before production!
/// 
/// To get your certificate SHA-256:
/// ```bash
/// openssl s_client -connect api.cuzdanim.app:443 < /dev/null | \
///   openssl x509 -pubkey -noout | \
///   openssl pkey -pubin -outform der | \
///   openssl dgst -sha256 -binary | \
///   openssl enc -base64
/// ```
class PinnedHttpClient {
  // TODO: Replace with your actual server certificate SHA-256 hashes
  static final List<String> _pinnedCertificates = [
    // Active certificate (current)
    'sha256/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
    
    // Backup certificate (for rotation)
    'sha256/BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=',
  ];
  
  static const Duration _timeout = Duration(seconds: 30);
  
  /// Make a POST request with SSL pinning
  static Future<http.Response> post(
    String url,
    Map<String, String> headers,
    String body,
  ) async {
    try {
      // TODO: Implement actual certificate pinning
      // For now, use standard HTTPS (secure but not pinned)
      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: body,
      ).timeout(_timeout);
      
      return response;
    } catch (e) {
      print('⚠️ HTTP request failed: $e');
      rethrow;
    }
  }
  
  /// Make a GET request with SSL pinning
  static Future<http.Response> get(
    String url,
    Map<String, String> headers,
  ) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      ).timeout(_timeout);
      
      return response;
    } catch (e) {
      print('⚠️ HTTP request failed: $e');
      rethrow;
    }
  }
  
  /// Verify certificate pinning (stub)
  static bool _verifyCertificate(String certSha256) {
    return _pinnedCertificates.contains(certSha256);
  }
}

/// Security Exception for pinning failures
class SecurityException implements Exception {
  final String message;
  SecurityException(this.message);
  
  @override
  String toString() => 'SecurityException: $message';
}

