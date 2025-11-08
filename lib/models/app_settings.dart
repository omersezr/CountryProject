import 'package:isar/isar.dart';

part 'app_settings.g.dart';

@collection
class AppSettings {
  Id id = 1; // Singleton

  late String currencyCode;

  late bool isPremium;

  String? premiumExpiryDate; // ISO8601 string for trial tracking

  late String themeMode; // 'light', 'dark', 'system'

  late String locale; // 'tr' or 'en'

  int? reminderHour;
  int? reminderMinute;

  late bool biometricEnabled;

  late bool largeFontMode;

  late int aiUsageCount; // For freemium limit (5 per month)

  String? lastAiResetDate; // ISO8601 string for monthly reset

  late bool notificationsEnabled;

  late bool cloudBackupEnabled;

  AppSettings({
    this.id = 1,
    this.currencyCode = 'TRY',
    this.isPremium = false,
    this.premiumExpiryDate,
    this.themeMode = 'system',
    this.locale = 'tr',
    this.reminderHour,
    this.reminderMinute,
    this.biometricEnabled = false,
    this.largeFontMode = false,
    this.aiUsageCount = 0,
    this.lastAiResetDate,
    this.notificationsEnabled = true,
    this.cloudBackupEnabled = false,
  });

  AppSettings copyWith({
    String? currencyCode,
    bool? isPremium,
    String? premiumExpiryDate,
    String? themeMode,
    String? locale,
    int? reminderHour,
    int? reminderMinute,
    bool? biometricEnabled,
    bool? largeFontMode,
    int? aiUsageCount,
    String? lastAiResetDate,
    bool? notificationsEnabled,
    bool? cloudBackupEnabled,
  }) {
    return AppSettings(
      id: id,
      currencyCode: currencyCode ?? this.currencyCode,
      isPremium: isPremium ?? this.isPremium,
      premiumExpiryDate: premiumExpiryDate ?? this.premiumExpiryDate,
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      largeFontMode: largeFontMode ?? this.largeFontMode,
      aiUsageCount: aiUsageCount ?? this.aiUsageCount,
      lastAiResetDate: lastAiResetDate ?? this.lastAiResetDate,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      cloudBackupEnabled: cloudBackupEnabled ?? this.cloudBackupEnabled,
    );
  }
}

