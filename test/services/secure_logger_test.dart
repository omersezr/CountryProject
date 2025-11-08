import 'package:flutter_test/flutter_test.dart';
import '../../lib/utils/secure_logger.dart';

/// Unit tests for SecureLogger
/// 
/// Tests:
/// 1. Passwords are removed from logs
/// 2. API keys are removed
/// 3. Emails are masked
/// 4. Financial amounts are masked
/// 5. Sensitive data detection works

void main() {
  group('SecureLogger', () {
    test('should remove passwords from metadata', () {
      final sanitized = SecureLogger._sanitizeMetadata({
        'userId': '123',
        'password': 'secret123',
        'email': 'test@example.com',
      });
      
      expect(sanitized.containsKey('password'), false);
      expect(sanitized.containsKey('userId'), true);
    });
    
    test('should remove API keys from metadata', () {
      final sanitized = SecureLogger._sanitizeMetadata({
        'action': 'api_call',
        'apiKey': 'sk-proj-abc123',
        'token': 'Bearer xyz',
      });
      
      expect(sanitized.containsKey('apiKey'), false);
      expect(sanitized.containsKey('token'), false);
      expect(sanitized['action'], equals('api_call'));
    });
    
    test('should mask email addresses', () {
      final sanitized = SecureLogger._sanitizeMetadata({
        'email': 'john.doe@example.com',
      });
      
      expect(sanitized['email'], equals('j***@example.com'));
    });
    
    test('should mask financial amounts', () {
      final sanitized = SecureLogger._sanitizeMetadata({
        'amount': 1234.56,
      });
      
      expect(sanitized['amount'], equals('***56'));
    });
    
    test('should mask names', () {
      final sanitized = SecureLogger._sanitizeMetadata({
        'firstName': 'John',
        'lastName': 'Doe',
      });
      
      expect(sanitized['firstName'], equals('J***'));
      expect(sanitized['lastName'], equals('D***'));
    });
    
    test('should detect sensitive data in strings', () {
      expect(SecureLogger.containsSensitiveData('password: secret'), true);
      expect(SecureLogger.containsSensitiveData('token: abc123'), true);
      expect(SecureLogger.containsSensitiveData('sk-proj-123'), true);
      expect(SecureLogger.containsSensitiveData('test@example.com'), true);
      expect(SecureLogger.containsSensitiveData('Hello world'), false);
    });
  });
}

