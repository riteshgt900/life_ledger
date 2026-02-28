import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  // Notification channel IDs
  static const String _billChannelId = 'life_ledger_bills';
  static const String _habitChannelId = 'life_ledger_habits';
  static const String _nudgeChannelId = 'life_ledger_nudge';
  static const String _mainChannelId = 'life_ledger_main';

  // Notification ID ranges to avoid collisions
  // Bills: 1000 + index
  // Habits: 2000 + index
  // Daily nudge: 9999
  // Immediate: 0–999

  Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/launcher_icon');
    const ios = DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    await _plugin.initialize(
      settings: InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (NotificationResponse r) {
        debugPrint('Notification tapped: ${r.payload}');
      },
    );

    // Request Android 13+ notification permission
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // Create notification channels
    await _createChannel(_billChannelId, 'Bill Reminders',
        'Upcoming bill due date reminders', Importance.high);
    await _createChannel(_habitChannelId, 'Habit Reminders',
        'Daily habit check-in reminders', Importance.defaultImportance);
    await _createChannel(_nudgeChannelId, 'Daily Nudge',
        'Evening reminder to log today\'s expenses', Importance.low);
    await _createChannel(_mainChannelId, 'Life Ledger Alerts',
        'General Life Ledger notifications', Importance.max);

    _initialized = true;
  }

  // ── Channel Creation ────────────────────────────────────────────────────────

  Future<void> _createChannel(String id, String name, String desc, Importance importance) async {
    final channel = AndroidNotificationChannel(id, name, description: desc, importance: importance);
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  // ── Immediate Notification ──────────────────────────────────────────────────

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    String channelId = _mainChannelId,
    String channelName = 'Life Ledger Alerts',
  }) async {
    if (!_initialized) await init();

    final androidDetails = AndroidNotificationDetails(
      channelId, channelName,
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(),
    );

    // flutter_local_notifications v20: show uses named params
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
  }

  // ── Scheduled Notification ──────────────────────────────────────────────────

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required String channelId,
    required String channelName,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    if (!_initialized) await init();
    if (scheduledDate.isBefore(DateTime.now())) return; // Skip past dates

    final androidDetails = AndroidNotificationDetails(
      channelId, channelName,
      importance: Importance.high,
      priority: Priority.high,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(),
    );

    final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tzDate,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payload,
      matchDateTimeComponents: matchDateTimeComponents,
    );
  }

  // ── Bill Reminder Notifications ─────────────────────────────────────────────

  /// Schedule a notification 2 days before each bill's due_day at 9:00 AM.
  /// Call this after loading bills from AppState.
  Future<void> scheduleBillReminders(List<Map<String, dynamic>> bills) async {
    if (!_initialized) await init();
    // Cancel existing bill notifications before rescheduling
    for (int i = 0; i < 50; i++) {
      await _plugin.cancel(id: 1000 + i);
    }

    final now = DateTime.now();
    for (int i = 0; i < bills.length && i < 50; i++) {
      final bill = bills[i];
      final dueDay = bill['due_day'] as int?;
      final title = bill['title'] as String? ?? 'Bill Reminder';
      final amount = (bill['amount'] as num?)?.toDouble() ?? 0;
      if (dueDay == null) continue;

      // Check if already paid this month
      final paidMs = bill['last_paid_at'] as int?;
      if (paidMs != null) {
        final paidDate = DateTime.fromMillisecondsSinceEpoch(paidMs);
        if (paidDate.month == now.month && paidDate.year == now.year) continue;
      }

      // Compute this month's due date (clamped to 28 for safety)
      final clampedDay = dueDay.clamp(1, 28);
      var dueDate = DateTime(now.year, now.month, clampedDay);
      // If already past, schedule for next month
      if (dueDate.isBefore(now)) {
        dueDate = DateTime(now.year, now.month + 1, clampedDay);
      }

      // Schedule 2 days before at 9 AM
      final notifyDate = DateTime(dueDate.year, dueDate.month, dueDate.day - 2, 9, 0);
      final amtStr = '₹${amount.toStringAsFixed(0)}';

      await _scheduleNotification(
        id: 1000 + i,
        title: '📅 Bill Due in 2 Days',
        body: '$title — $amtStr due on the ${dueDay}th',
        scheduledDate: notifyDate,
        channelId: _billChannelId,
        channelName: 'Bill Reminders',
        payload: 'bill:${bill['id']}',
      );
    }
  }

  /// Cancel notification for a specific bill (e.g., after marking as paid).
  Future<void> cancelBillNotification(int billIndex) async {
    await _plugin.cancel(id: 1000 + billIndex);
  }

  // ── Habit Reminder Notifications ─────────────────────────────────────────────

  /// Schedule a daily habit reminder at [hour]:[minute].
  Future<void> scheduleHabitReminder({
    int id = 2000,
    String habitName = 'your habits',
    int hour = 8,
    int minute = 0,
  }) async {
    if (!_initialized) await init();
    await _plugin.cancel(id: id); // Cancel existing

    final now = DateTime.now();
    var scheduledTime = DateTime(now.year, now.month, now.day, hour, minute);
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    await _scheduleNotification(
      id: id,
      title: '🌟 Habit Check-In',
      body: 'Time to check off $habitName for today!',
      scheduledDate: scheduledTime,
      channelId: _habitChannelId,
      channelName: 'Habit Reminders',
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
    );
  }

  // ── Daily Expense Nudge ─────────────────────────────────────────────────────

  /// Schedule a daily 9 PM reminder to log today's expenses.
  Future<void> scheduleDailyExpenseNudge() async {
    if (!_initialized) await init();
    const id = 9999;
    await _plugin.cancel(id: id);

    final now = DateTime.now();
    var scheduledTime = DateTime(now.year, now.month, now.day, 21, 0);
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    await _scheduleNotification(
      id: id,
      title: '📝 Log Today\'s Expenses',
      body: 'Don\'t forget to add any unlogged transactions from today!',
      scheduledDate: scheduledTime,
      channelId: _nudgeChannelId,
      channelName: 'Daily Nudge',
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily at 9 PM
    );
  }

  // ── Cancel ─────────────────────────────────────────────────────────────────

  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id: id);
  }

  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }
}
