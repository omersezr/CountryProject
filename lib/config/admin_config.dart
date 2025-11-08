/// Admin configuration
/// Defines who has access to admin features
class AdminConfig {
  /// List of admin email addresses
  static const List<String> adminEmails = [
    'admin@cuzdanim.app',
    'developer@cuzdanim.app',
    // Add more admin emails here
  ];

  /// Secret admin password (for emergency access)
  /// TODO: Change this in production!
  static const String adminPassword = 'cuzdanim2024';

  /// Check if email is admin
  static bool isAdmin(String? email) {
    if (email == null || email.isEmpty) return false;
    return adminEmails.contains(email.toLowerCase().trim());
  }

  /// Verify admin password
  static bool verifyPassword(String password) {
    return password == adminPassword;
  }

  /// Admin features flags
  static const features = {
    'ad_analytics': true,
    'user_management': true,
    'revenue_reports': true,
    'push_notifications': true,
    'feature_flags': true,
    'error_logs': true,
  };
}

