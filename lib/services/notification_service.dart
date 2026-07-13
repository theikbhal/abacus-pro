import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(settings);
  }

  Future<void> showStreakReminder(int streak) async {
    await _plugin.show(
      0,
      '🔥 Don\'t break your $streak-day streak!',
      'Just 5 minutes of practice keeps your streak alive!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'streak_reminder',
          'Streak Reminder',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> showDailyChallenge() async {
    await _plugin.show(
      1,
      '⚡ Daily Challenge Ready!',
      'A new challenge awaits. Complete it for bonus XP!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_challenge',
          'Daily Challenge',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> showAchievementUnlocked(String title) async {
    await _plugin.show(
      2,
      '🏅 Achievement Unlocked: $title',
      'Congratulations! Check your achievements!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'achievements',
          'Achievements',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> showReferralBonus(int xp) async {
    await _plugin.show(
      3,
      '🎁 +$xp XP Referral Bonus!',
      'A friend joined using your code! Keep inviting!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'referrals',
          'Referrals',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
