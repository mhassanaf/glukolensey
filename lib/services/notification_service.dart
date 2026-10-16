import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/notification_settings.dart';

/// Callback type for handling notification taps.
/// [tabIndex] is the main navigation tab to jump to:
///   0 = Dashboard, 2 = AI Scanner
typedef NotificationTapCallback = void Function(int tabIndex);

/// Service for scheduling local notifications (meal reminders & daily check-in).
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  /// External tap handler — set this from main.dart after the app boots.
  static NotificationTapCallback? onNotificationTap;

  // ─── Notification IDs ─────────────────────────────────────────────────────
  static const int _breakfastReminderId = 1001;
  static const int _lunchReminderId = 1002;
  static const int _dinnerReminderId = 1003;
  static const int _dailyCheckinReminderId = 1004;

  // ─── Payload constants (used to route tap → correct tab) ─────────────────
  static const String _payloadScanner = 'tab:2';    // AI Scanner tab
  static const String _payloadDashboard = 'tab:0';  // Dashboard (Habit Builder)

  // ─── Notification channels ────────────────────────────────────────────────
  static const _mealScanDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'glukolens_meal_scan',
      '🍽️ Pengingat Scan Makan',
      channelDescription:
          'Notifikasi pengingat untuk scan makanan sebelum jam makan',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      enableVibration: true,
    ),
  );

  static const _streakDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'glukolens_streak',
      '🔥 Streak Kebiasaan Harian',
      channelDescription:
          'Pengingat malam hari untuk mengisi checkin kebiasaan sehat',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
      enableVibration: false,
    ),
  );

  // ─── Initialize ───────────────────────────────────────────────────────────

  /// Initialize the notification plugin and timezone data.
  /// Call once in main() after WidgetsFlutterBinding.ensureInitialized().
  static Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {
      tz.setLocalLocation(tz.local);
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _handleTap,
    );

    // Request notification permission on Android 13+ & exact alarms on Android 12+
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
      try {
        await androidPlugin.requestExactAlarmsPermission();
      } catch (_) {}
    }

    _initialized = true;
  }

  // ─── Tap Handler ─────────────────────────────────────────────────────────

  static void _handleTap(NotificationResponse response) {
    final payload = response.payload ?? '';
    if (payload == _payloadScanner) {
      onNotificationTap?.call(2); // AI Scanner
    } else if (payload == _payloadDashboard) {
      onNotificationTap?.call(0); // Dashboard
    }
  }

  // ─── Public API ───────────────────────────────────────────────────────────

  /// Schedule all reminders using the provided [settings].
  /// Cancels existing schedules first to prevent duplicates.
  static Future<void> rescheduleFromSettings(
      NotificationSettings settings) async {
    // Always cancel existing schedules before rescheduling
    await _plugin.cancel(_breakfastReminderId);
    await _plugin.cancel(_lunchReminderId);
    await _plugin.cancel(_dinnerReminderId);
    await _plugin.cancel(_dailyCheckinReminderId);

    if (settings.breakfastEnabled) {
      final t = settings.breakfastNotifTime;
      await _scheduleDailyNotification(
        id: _breakfastReminderId,
        hour: t.hour,
        minute: t.minute,
        title: '🍳 Siap Sarapan?',
        body:
            'Sebentar lagi sarapan! Buka GlukoLens sekarang dan scan makananmu — jaga kadar gula tetap stabil sejak pagi ☀️',
        details: _mealScanDetails,
        payload: _payloadScanner,
      );
    }

    if (settings.lunchEnabled) {
      final t = settings.lunchNotifTime;
      await _scheduleDailyNotification(
        id: _lunchReminderId,
        hour: t.hour,
        minute: t.minute,
        title: '🍱 Makan Siang Sebentar Lagi',
        body:
            '${settings.mealReminderOffsetMinutes} menit lagi makan siang. Yuk scan dulu menunya biar tahu berapa kandungan gulanya!',
        details: _mealScanDetails,
        payload: _payloadScanner,
      );
    }

    if (settings.dinnerEnabled) {
      final t = settings.dinnerNotifTime;
      await _scheduleDailyNotification(
        id: _dinnerReminderId,
        hour: t.hour,
        minute: t.minute,
        title: '🍽️ Makan Malam Hampir Tiba',
        body:
            'Sebelum makan malam, scan dulu ya! Malam hari sering jadi jebakan gula tersembunyi 🚨',
        details: _mealScanDetails,
        payload: _payloadScanner,
      );
    }

    if (settings.streakReminderEnabled) {
      final t = settings.streakReminderTime;
      await _scheduleDailyNotification(
        id: _dailyCheckinReminderId,
        hour: t.hour,
        minute: t.minute,
        title: '🔥 Streak Kamu Menunggu!',
        body:
            'Sudah scan makanan 3x hari ini? Selesaikan juga checkin kebiasaan sehatmu sebelum hari berakhir!',
        details: _streakDetails,
        payload: _payloadDashboard,
      );
    }
  }

  /// Legacy convenience method — schedule with default settings.
  /// Used by existing call in main.dart before settings are loaded.
  static Future<void> scheduleAllReminders() async {
    await rescheduleFromSettings(const NotificationSettings());
  }

  /// Send an immediate test/preview notification for a specific slot.
  static Future<void> previewMealNotification(String slot) async {
    late String title;
    late String body;
    switch (slot) {
      case 'breakfast':
        title = '🍳 Siap Sarapan? (Preview)';
        body = 'Ini contoh notifikasi scan sarapan GlukoLens!';
        break;
      case 'lunch':
        title = '🍱 Makan Siang Sebentar Lagi (Preview)';
        body = 'Ini contoh notifikasi scan makan siang GlukoLens!';
        break;
      case 'dinner':
        title = '🍽️ Makan Malam Hampir Tiba (Preview)';
        body = 'Ini contoh notifikasi scan makan malam GlukoLens!';
        break;
      default:
        title = '🔥 Streak Kamu Menunggu! (Preview)';
        body = 'Ini contoh notifikasi streak harian GlukoLens!';
    }
    await _plugin.show(9998, title, body, _mealScanDetails,
        payload: _payloadScanner);
  }

  /// Show an instant test notification immediately (for UI preview/legacy).
  static Future<void> showTestNotification() async {
    await _plugin.show(
      9999,
      '🍳 Sarapan Pagi (Uji Coba)',
      'Jangan lupa scan makanan sarapanmu dengan GlukoLens AI! 🔥',
      _mealScanDetails,
      payload: _payloadScanner,
    );
  }

  /// Cancel all scheduled reminders (e.g. on logout).
  static Future<void> cancelAllReminders() async {
    await _plugin.cancelAll();
  }

  // ─── Internal helpers ─────────────────────────────────────────────────────

  /// Schedule a repeating daily notification at [hour]:[minute].
  /// Falls back to inexact alarm if exact alarm permission is denied.
  static Future<void> _scheduleDailyNotification({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    required NotificationDetails details,
    String? payload,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    // If the time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: payload,
      );
    } catch (_) {
      // Fallback: inexact alarm (works even without SCHEDULE_EXACT_ALARM)
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: payload,
      );
    }
  }
}
