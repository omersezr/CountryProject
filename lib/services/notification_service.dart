import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../data/settings_repository.dart';

/// Local notification service for reminders and alerts
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  /// Initialize notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _isInitialized = true;
  }

  void _onNotificationTap(NotificationResponse response) {
    // Handle notification tap
    print('Notification tapped: ${response.payload}');
    // TODO: Navigate to appropriate screen based on payload
  }

  /// Request notification permissions (iOS)
  Future<bool> requestPermissions() async {
    if (!_isInitialized) await initialize();

    final result = await _notifications
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    return result ?? true;
  }

  /// Schedule daily reminder
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    if (!_isInitialized) await initialize();

    await _notifications.zonedSchedule(
      0, // Notification ID
      title,
      body,
      _nextInstanceOfTime(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily Reminder',
          channelDescription: 'Daily reminder to track expenses',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Cancel daily reminder
  Future<void> cancelDailyReminder() async {
    await _notifications.cancel(0);
  }

  /// Show budget alert notification
  Future<void> showBudgetAlert({
    required String categoryName,
    required double percentage,
    required String currencySymbol,
  }) async {
    if (!_isInitialized) await initialize();

    await _notifications.show(
      percentage >= 100 ? 1 : 2, // Different IDs for exceeded vs warning
      percentage >= 100 ? 'Bütçe Aşıldı!' : 'Bütçe Uyarısı',
      '$categoryName kategorisi bütçenizin %${percentage.toStringAsFixed(0)}\'sine ulaştı',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'budget_alerts',
          'Budget Alerts',
          channelDescription: 'Notifications for budget warnings and limits',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFFFF5252),
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  /// Show goal achieved notification
  Future<void> showGoalAchieved({
    required String goalTitle,
  }) async {
    if (!_isInitialized) await initialize();

    await _notifications.show(
      3,
      'Hedef Tamamlandı! 🎉',
      'Tebrikler! "$goalTitle" hedefinizi tamamladınız!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'goal_notifications',
          'Goal Notifications',
          channelDescription: 'Notifications for goal achievements',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFF4CAF50),
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  /// Show anomaly detection alert
  Future<void> showAnomalyAlert({
    required String message,
  }) async {
    if (!_isInitialized) await initialize();

    await _notifications.show(
      4,
      'Olağandışı Harcama Tespit Edildi',
      message,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'anomaly_alerts',
          'Anomaly Alerts',
          channelDescription: 'Notifications for unusual spending patterns',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFFFF9800),
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  /// Calculate next instance of specified time
  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  /// Update daily reminder from settings
  Future<void> updateFromSettings(SettingsRepository settingsRepo) async {
    final settings = await settingsRepo.get();

    if (!settings.notificationsEnabled) {
      await cancelDailyReminder();
      return;
    }

    if (settings.reminderHour != null && settings.reminderMinute != null) {
      await scheduleDailyReminder(
        hour: settings.reminderHour!,
        minute: settings.reminderMinute!,
        title: settings.locale == 'tr' 
            ? 'Harcama Hatırlatması' 
            : 'Expense Reminder',
        body: settings.locale == 'tr'
            ? 'Harcamalarınızı eklemeyi unutmayın!'
            : 'Don\'t forget to add your expenses!',
      );
    }
  }

  /// Cancel all notifications
  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}

