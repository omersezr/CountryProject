import 'package:flutter/material.dart';

/// Security Service
/// Centralized security checks and device verification
/// 
/// IMPORTANT: Install required packages:
/// - flutter_jailbreak_detection: ^1.10.0
/// - device_info_plus: ^9.1.0
class SecurityService {
  /// Check if device is secure (not rooted/jailbroken)
  /// 
  /// Returns:
  /// - true: Device is secure
  /// - false: Device is rooted/jailbroken or in developer mode
  static Future<bool> isDeviceSecure() async {
    try {
      // TODO: Install flutter_jailbreak_detection package
      // import 'package:flutter_jailbreak_detection/flutter_jailbreak_detection.dart';
      // 
      // final isJailbroken = await FlutterJailbreakDetection.jailbroken;
      // final isDeveloperMode = await FlutterJailbreakDetection.developerMode;
      // 
      // return !isJailbroken && !isDeveloperMode;
      
      // STUB: Always return true in development
      print('⚠️ WARNING: Using stub security check! Implement root detection before production.');
      return true;
    } catch (e) {
      print('❌ Security check failed: $e');
      // Fail closed: assume insecure
      return false;
    }
  }
  
  /// Check device security on app launch
  /// Shows warning dialog if device is compromised
  static Future<void> checkDeviceSecurityOnLaunch(BuildContext context) async {
    final isSecure = await isDeviceSecure();
    
    if (!isSecure && context.mounted) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange),
              SizedBox(width: 8),
              Text('Güvenlik Uyarısı'),
            ],
          ),
          content: const Text(
            'Cihazınız root/jailbreak edilmiş görünüyor veya geliştirici modunda çalışıyor.\n\n'
            'Güvenlik nedeniyle bazı özellikler (bulut yedekleme, biyometrik kilit) kısıtlanacaktır.\n\n'
            'Finansal verilerinizin güvenliği için normal bir cihaz kullanmanızı öneririz.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Exit app
                // SystemNavigator.pop();
              },
              child: const Text('Uygulamayı Kapat'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Continue with degraded features
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.orange,
              ),
              child: const Text('Risk Alarak Devam Et'),
            ),
          ],
        ),
      );
    }
  }
  
  /// Get device security status
  /// 
  /// Returns map with:
  /// - isRooted: bool
  /// - isDeveloperMode: bool
  /// - isEmulator: bool
  /// - isSecure: bool (overall status)
  static Future<Map<String, bool>> getDeviceSecurityStatus() async {
    // TODO: Implement detailed security checks
    
    return {
      'isRooted': false,
      'isDeveloperMode': false,
      'isEmulator': false,
      'isSecure': true,
    };
  }
  
  /// Enable security features based on device status
  /// 
  /// If device is compromised:
  /// - Disable cloud backup
  /// - Disable biometric authentication
  /// - Show warnings
  static Future<void> configureSecurityFeatures(bool isSecure) async {
    if (!isSecure) {
      // TODO: Disable sensitive features
      print('⚠️ Device not secure - disabling cloud backup and biometric lock');
    }
  }
}

