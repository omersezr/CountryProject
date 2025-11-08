import '../models/app_settings.dart';
import 'isar_service.dart';

class SettingsRepository {
  final IsarService _isarService = IsarService();

  Future<AppSettings> get() async {
    final db = await _isarService.isar;
    var settings = await db.appSettings.get(1);
    
    if (settings == null) {
      settings = AppSettings();
      await db.writeTxn(() async {
        await db.appSettings.put(settings!);
      });
    }
    
    return settings;
  }

  Future<void> update(AppSettings settings) async {
    final db = await _isarService.isar;
    await db.writeTxn(() async {
      await db.appSettings.put(settings);
    });
  }

  Future<void> setPremium(bool value, {DateTime? expiryDate}) async {
    final settings = await get();
    final updated = settings.copyWith(
      isPremium: value,
      premiumExpiryDate: expiryDate?.toIso8601String(),
    );
    await update(updated);
  }

  Future<void> incrementAiUsage() async {
    final settings = await get();
    
    // Check if we need to reset monthly counter
    final now = DateTime.now();
    final lastReset = settings.lastAiResetDate != null 
        ? DateTime.parse(settings.lastAiResetDate!)
        : null;
    
    int newCount = settings.aiUsageCount;
    String? newResetDate = settings.lastAiResetDate;
    
    if (lastReset == null || 
        now.month != lastReset.month || 
        now.year != lastReset.year) {
      // Reset counter for new month
      newCount = 1;
      newResetDate = now.toIso8601String();
    } else {
      newCount = settings.aiUsageCount + 1;
    }
    
    final updated = settings.copyWith(
      aiUsageCount: newCount,
      lastAiResetDate: newResetDate,
    );
    await update(updated);
  }

  Future<bool> canUseAi() async {
    final settings = await get();
    
    if (settings.isPremium) return true;
    
    // Check monthly limit for free users
    return settings.aiUsageCount < 5;
  }
}

