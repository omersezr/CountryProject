import 'package:flutter/foundation.dart';

/// Secure Logger
/// Sanitizes sensitive data before logging
/// 
/// Usage:
/// ```dart
/// SecureLogger.log('User logged in', metadata: {
///   'userId': user.id,  // OK
///   'email': user.email,  // Will be masked
/// });
/// ```
class SecureLogger {
  /// Log message with optional metadata
  /// 
  /// In development: prints to console
  /// In production: sends to Crashlytics with PII scrubbed
  static void log(String message, {Map<String, dynamic>? metadata}) {
    if (kDebugMode) {
      // Development: print to console
      print('[DEBUG] $message');
      if (metadata != null && metadata.isNotEmpty) {
        print('[METADATA] ${_sanitizeMetadata(metadata)}');
      }
    } else {
      // Production: send to Crashlytics (with sanitization)
      // TODO: Install firebase_crashlytics
      // FirebaseCrashlytics.instance.log('$message | ${_sanitizeMetadata(metadata)}');
      
      // For now, do nothing in production (no debug logs)
    }
  }
  
  /// Record error with sanitized metadata
  static void recordError(
    dynamic error,
    StackTrace stack, {
    bool fatal = false,
    Map<String, dynamic>? metadata,
  }) {
    if (kDebugMode) {
      print('[ERROR] $error');
      print('[STACK] $stack');
      if (metadata != null) {
        print('[METADATA] ${_sanitizeMetadata(metadata)}');
      }
    } else {
      // Production: send to Crashlytics
      // TODO: Install firebase_crashlytics
      // FirebaseCrashlytics.instance.recordError(
      //   error,
      //   stack,
      //   fatal: fatal,
      //   information: ['Metadata: ${_sanitizeMetadata(metadata)}'],
      // );
    }
  }
  
  /// Sanitize metadata to remove sensitive information
  /// 
  /// Removes:
  /// - Passwords, tokens, API keys
  /// - Email addresses (masks)
  /// - Financial amounts (keeps last 2 digits)
  /// - Personal names
  static Map<String, dynamic> _sanitizeMetadata(Map<String, dynamic>? data) {
    if (data == null || data.isEmpty) return {};
    
    final sanitized = Map<String, dynamic>.from(data);
    
    // Remove completely
    final sensitiveKeys = [
      'password',
      'token',
      'apiKey',
      'api_key',
      'secret',
      'accessToken',
      'refreshToken',
      'jwt',
      'bearer',
    ];
    
    for (final key in sensitiveKeys) {
      sanitized.remove(key);
      sanitized.remove(key.toLowerCase());
    }
    
    // Mask email
    if (sanitized.containsKey('email')) {
      final email = sanitized['email'].toString();
      sanitized['email'] = _maskEmail(email);
    }
    
    // Mask amounts (keep last 2 digits)
    if (sanitized.containsKey('amount')) {
      final amount = sanitized['amount'];
      if (amount is num) {
        final str = amount.toString();
        sanitized['amount'] = str.length > 2
            ? '***${str.substring(str.length - 2)}'
            : '***';
      }
    }
    
    // Mask names
    final nameKeys = ['name', 'fullName', 'firstName', 'lastName'];
    for (final key in nameKeys) {
      if (sanitized.containsKey(key)) {
        final name = sanitized[key].toString();
        sanitized[key] = name.isNotEmpty ? '${name[0]}***' : '***';
      }
    }
    
    return sanitized;
  }
  
  /// Mask email address
  /// 
  /// Example: john.doe@example.com → j***@example.com
  static String _maskEmail(String email) {
    if (!email.contains('@')) return '***';
    
    final parts = email.split('@');
    if (parts[0].isEmpty) return '***@${parts[1]}';
    
    return '${parts[0][0]}***@${parts[1]}';
  }
  
  /// Check if a string contains sensitive data
  static bool containsSensitiveData(String text) {
    final lowerText = text.toLowerCase();
    
    // Check for common sensitive patterns
    final patterns = [
      'password',
      'token',
      'api key',
      'secret',
      'bearer',
      'sk-proj',  // OpenAI API key prefix
      '@',  // Email
      RegExp(r'\d{4}[-\s]?\d{4}[-\s]?\d{4}[-\s]?\d{4}'),  // Credit card
      RegExp(r'\b\d{3}-\d{2}-\d{4}\b'),  // SSN
    ];
    
    for (final pattern in patterns) {
      if (pattern is String && lowerText.contains(pattern)) {
        return true;
      } else if (pattern is RegExp && pattern.hasMatch(text)) {
        return true;
      }
    }
    
    return false;
  }
  
  /// Log transaction (with amount masked)
  static void logTransaction(String action, double amount, String category) {
    log('Transaction: $action', metadata: {
      'action': action,
      'amount': amount,  // Will be masked to ***XX
      'category': category,
    });
  }
  
  /// Log API call (with sanitization)
  static void logApiCall(String endpoint, int statusCode, {int? responseTime}) {
    log('API Call: $endpoint', metadata: {
      'endpoint': endpoint,
      'statusCode': statusCode,
      'responseTime': responseTime,
    });
  }
}

